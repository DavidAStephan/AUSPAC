#!/usr/bin/env python3
"""apply_SP_H2a.py -- ROW SP.H2a (R280, PREREG_SP_H2a.md; register §1.-917): the expenditure-deflator HISTORIES are the ABS data (audit H2), not the
ported laws run with a zero residual. In prices.m, after each family's law recursion, a DATA OVERLAY replaces the inflation history by the data
(100*dlog of the ABS 5206 implicit price deflator; imports split into fuel = the 6457 SITC-3 import price index and non-fuel = the remainder at the
model's own weights w_m_ne / w_m_e), re-accumulates the level with the family's own accumulator from the family's own seed (the EC gap stays zero at
the recursion start), and stores the law's residual on history (data minus the law evaluated on data lags) in res_AU_PI_*. The laws, their ported
coefficients and the forward model are unchanged; each family's law-satisfaction check now subtracts its residual. Order matters: imports first,
because the business-investment and dwelling laws and stars read the import composite (Mp, pml).
Data: data/abs_expenditure_deflators_q.csv (data/build_expenditure_deflators_q.py). Usage: apply_SP_H2a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
FAM = set(sys.argv[sys.argv.index('--families') + 1].split(',')) if '--families' in sys.argv else {'M', 'IB', 'IH', 'X'}   # R281 per-family diagnosis
assert FAM <= {'M', 'IB', 'IH', 'X'}, FAM
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'blocks/prices.m'
OVL = '--overlay-only' in sys.argv   # SP.H2a-R: the reader and the dwelling.m retirement are already on the tree; only the family overlays
if not OVL: assert 'ROW SP.H2a' not in (root / F).read_text(encoding='utf-8'), 'apply_SP_H2a: sentinel present'
else: assert 'h2a_pi = @(col)' in (root / F).read_text(encoding='utf-8'), 'apply_SP_H2a --overlay-only: the data reader is not on the tree'

# 0. the data reader, right after the anchor-inflation history it is aligned with
if not OVL: rep(F, "Bq = dbase.AU_PIBAR.data;\n",
       "Bq = dbase.AU_PIBAR.data;\n"
       "% ⭐ ROW SP.H2a (R280, register §1.-917, audit H2): the EXPENDITURE-DEFLATOR DATA the price laws stand for -- ABS 5206 T5 implicit price deflators\n"
       "% (SA) and the 6457 SITC-3 fuel import price index, data/abs_expenditure_deflators_q.csv (data/build_expenditure_deflators_q.py). h2a_pi(col) is\n"
       "% 100*dlog of a column on the dbase's quarters (NaN where the data is missing). Each family below overlays its law history with these.\n"
       "h2a_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), ...\n"
       "                   'abs_expenditure_deflators_q.csv');\n"
       "h2a_k = str2double(extractBefore(h2a_T.date, 'Q'))*4 + str2double(extractAfter(h2a_T.date, 'Q')) - 1;\n"
       "h2a_d1 = sscanf(char(dbase.dates(1)), '%dQ%d'); h2a_kr = h2a_d1(1)*4 + h2a_d1(2) - 1 + (0:dbase.nobs-1)';\n"
       "h2a_lv = @(col) arrayfun(@(k) h2a_pick(h2a_T.(col), h2a_k, k), h2a_kr);\n"
       "h2a_pi = @(col) [NaN; 100*diff(log(h2a_lv(col)))];\n")

# 1. IMPORTS (fuel / non-fuel), right after their recursion
if 'M' in FAM: rep(F, "pmne(~finpm)  = NaN;   pmnel(~finpm) = NaN;\npme(~finpm)   = NaN;   pmel(~finpm)  = NaN;\n",
       "pmne(~finpm)  = NaN;   pmnel(~finpm) = NaN;\npme(~finpm)   = NaN;   pmel(~finpm)  = NaN;\n"
       "% ⭐ ROW SP.H2a: DATA OVERLAY -- fuel = the 6457 SITC-3 import price index, non-fuel = the 5206 imports IPD net of fuel at the model's weights\n"
       "% (the composite identity AU_PI_M = w_m_ne*AU_PI_M_NE + w_m_e*AU_PI_M_E then holds on the data); levels re-accumulated from the same seeds; the\n"
       "% laws' residuals on history are data minus the law on data lags. [superseded 2026-10-19, row SP.H2a] the ported laws with zero residuals.\n"
       "h2a_m = h2a_pi('ipd_m'); h2a_e = h2a_pi('mpi_fuel');\n"
       "h2a_ne = (h2a_m - pprod('w_m_e')*h2a_e)/pprod('w_m_ne');\n"
       "assert(all(isfinite(h2a_ne(finpm))) && all(isfinite(h2a_e(finpm))), 'prices ROW SP.H2a: import-price data missing inside the evaluable range');\n"
       "pmne(finpm) = h2a_ne(finpm); pme(finpm) = h2a_e(finpm);\n"
       "h2a_res_ne = zeros(size(pmne)); h2a_res_e = zeros(size(pme));\n"
       "for t = i0m+1:numel(Bq)\n"
       "    if finpm(t)\n"
       "        pmnel(t) = pmnel(t-1) + (pmne(t) - Bq(t)) + port_pib.au_piss_au;\n"
       "        pmel(t)  = pmel(t-1)  + (pme(t)  - Bq(t)) + port_pib.au_piss_au;\n"
       "        h2a_res_ne(t) = pmne(t) - (port_pmx.au_pmne_rho*pmne(t-1) + port_pmx.au_pmne_alpha*dpq(t) ...\n"
       "            + (1 - port_pmx.au_pmne_rho - port_pmx.au_pmne_alpha)*Bq(t) + port_pmx.au_pmne_sr*(pcmA(t) - pcmA(t-1)) ...\n"
       "            + port_pmx.au_pmne_ecm*(starne_g(t-1) - pmnel(t-1)));\n"
       "        h2a_res_e(t) = pme(t) - (port_pmx.au_pme_rho*pme(t-1) + port_pmx.au_pme_alpha*dpq(t) ...\n"
       "            + (1 - port_pmx.au_pme_rho - port_pmx.au_pme_alpha)*Bq(t) + port_pmx.au_pme_sr*(fuelaud(t) - fuelaud(t-1)) ...\n"
       "            + port_pmx.au_pme_ecm*(stare_g(t-1) - pmel(t-1)));\n"
       "    end\n"
       "end\n"
       "fprintf('prices ROW SP.H2a: imports on DATA -- residual sd non-fuel %.3f, fuel %.3f %%/q (law history replaced)\\n', std(h2a_res_ne(finpm)), std(h2a_res_e(finpm)));\n")
if 'M' in FAM: rep(F, "dbase.res_AU_PI_M_NE   = dseries(zeros(size(pmne)), dbase.dates(1), 'res_AU_PI_M_NE');\n"
       "dbase.res_AU_PI_M_E    = dseries(zeros(size(pme)),  dbase.dates(1), 'res_AU_PI_M_E');\n",
       "dbase.res_AU_PI_M_NE   = dseries(h2a_res_ne, dbase.dates(1), 'res_AU_PI_M_NE');   % ROW SP.H2a: data minus the law\n"
       "dbase.res_AU_PI_M_E    = dseries(h2a_res_e,  dbase.dates(1), 'res_AU_PI_M_E');    % ROW SP.H2a\n")

# 2. BUSINESS INVESTMENT
if 'IB' in FAM: rep(F, "pib(~finm) = NaN; pibl(~finm) = NaN;\n",
       "pib(~finm) = NaN; pibl(~finm) = NaN;\n"
       "% ⭐ ROW SP.H2a: DATA OVERLAY -- the 5206 total private business investment IPD (A2303710J); level re-accumulated from the same seed; residual = data\n"
       "% minus the law on data lags (the import composite Mp is already the data). [superseded 2026-10-19, row SP.H2a] the law with a zero residual.\n"
       "h2a_ib = h2a_pi('ipd_ib');\n"
       "assert(all(isfinite(h2a_ib(finm))), 'prices ROW SP.H2a: business-investment IPD missing inside the evaluable range');\n"
       "pib(finm) = h2a_ib(finm); h2a_res_ib = zeros(size(pib));\n"
       "for t = i0n+1:numel(Bq)\n"
       "    if finm(t)\n"
       "        pibl(t) = pibl(t-1) + (pib(t) - Bq(t)) + port_pib.au_piss_au;\n"
       "        h2a_res_ib(t) = pib(t) - (port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) + w_bar*Bq(t) ...\n"
       "            + port_pib.au_b_ecm_pib*(pibstar_g(t-1) - pibl(t-1)));\n"
       "    end\n"
       "end\n"
       "fprintf('prices ROW SP.H2a: business investment on DATA -- residual mean %+.3f sd %.3f %%/q\\n', mean(h2a_res_ib(finm)), std(h2a_res_ib(finm)));\n")
if 'IB' in FAM: rep(F, "dbase.res_AU_PI_IB   = dseries(zeros(size(pib)), dbase.dates(1), 'res_AU_PI_IB');\n",
       "dbase.res_AU_PI_IB   = dseries(h2a_res_ib, dbase.dates(1), 'res_AU_PI_IB');   % ROW SP.H2a: data minus the law\n")
if 'IB' in FAM: rep(F, "        chk_a4(t) = pib(t) - (port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) ...\n"
       "                    + w_bar*Bq(t) + port_pib.au_b_ecm_pib*(pibstar_g(t-1) - pibl(t-1)));\n",
       "        chk_a4(t) = pib(t) - (port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) ...\n"
       "                    + w_bar*Bq(t) + port_pib.au_b_ecm_pib*(pibstar_g(t-1) - pibl(t-1))) - h2a_res_ib(t);   % ROW SP.H2a: + its residual\n")

# 3. DWELLINGS
if 'IH' in FAM: rep(F, "pih(~finh) = NaN; pihl(~finh) = NaN; pih0(~finh) = NaN; pihstar(~isfinite(pihstar)) = NaN;   % §8.4: never a carried value\n",
       "pih(~finh) = NaN; pihl(~finh) = NaN; pih0(~finh) = NaN; pihstar(~isfinite(pihstar)) = NaN;   % §8.4: never a carried value\n"
       "% ⭐ ROW SP.H2a: DATA OVERLAY -- the 5206 private dwellings IPD (A2303713R); level re-accumulated; residual = data minus the law on data lags.\n"
       "h2a_ih = h2a_pi('ipd_ih');\n"
       "assert(all(isfinite(h2a_ih(finh))), 'prices ROW SP.H2a: dwellings IPD missing inside the evaluable range');\n"
       "pih(finh) = h2a_ih(finh); h2a_res_ih = zeros(size(pih));\n"
       "for t = i0h+1:numel(Bq)\n"
       "    if finh(t)\n"
       "        pihl(t) = pihl(t-1) + (pih(t) - Bq(t)) + port_pib.au_piss_au;\n"
       "        h2a_res_ih(t) = pih(t) - (port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...\n"
       "            + wbar_h*Bq(t) + port_pih.au_b_ecm_pih*(pihstar_g(t-1) - pihl(t-1)));\n"
       "    end\n"
       "end\n"
       "fprintf('prices ROW SP.H2a: dwellings on DATA -- residual mean %+.3f sd %.3f %%/q\\n', mean(h2a_res_ih(finh)), std(h2a_res_ih(finh)));\n")
if 'IH' in FAM: rep(F, "        chk_h1(t) = pih(t) - (port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...\n"
       "                    + wbar_h*Bq(t) + port_pih.au_b_ecm_pih*(pihstar_g(t-1) - pihl(t-1)));\n",
       "        chk_h1(t) = pih(t) - (port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...\n"
       "                    + wbar_h*Bq(t) + port_pih.au_b_ecm_pih*(pihstar_g(t-1) - pihl(t-1))) - h2a_res_ih(t);   % ROW SP.H2a\n")
if 'IH' in FAM: rep(F, "dbase.res_AU_PI_IH   = dseries(zeros(size(pih)), dbase.dates(1), 'res_AU_PI_IH');\n",
       "dbase.res_AU_PI_IH   = dseries(h2a_res_ih, dbase.dates(1), 'res_AU_PI_IH');   % ROW SP.H2a: data minus the law\n")

# 4. EXPORTS
if 'X' in FAM: rep(F, "pix(~finx) = NaN; pxl(~finx) = NaN; pix0(~finx) = NaN; pxstar(~isfinite(pxstar)) = NaN;   % §8.4: never a carried value\n",
       "pix(~finx) = NaN; pxl(~finx) = NaN; pix0(~finx) = NaN; pxstar(~isfinite(pxstar)) = NaN;   % §8.4: never a carried value\n"
       "% ⭐ ROW SP.H2a: DATA OVERLAY -- the 5206 exports IPD (A2303728F); level re-accumulated; residual = data minus the law on data lags.\n"
       "h2a_x = h2a_pi('ipd_x');\n"
       "assert(all(isfinite(h2a_x(finx))), 'prices ROW SP.H2a: exports IPD missing inside the evaluable range');\n"
       "pix(finx) = h2a_x(finx); h2a_res_x = zeros(size(pix));\n"
       "for t = i0x+1:numel(Bq)\n"
       "    if finx(t)\n"
       "        pxl(t) = pxl(t-1) + (pix(t) - Bq(t)) + port_pib.au_piss_au;\n"
       "        h2a_res_x(t) = pix(t) - (port_px.au_rho_px*pix(t-1) + port_px.au_alpha_px*dpq(t) + wbar_x*Bq(t) ...\n"
       "            + port_px.au_b_sr_px*(oilaud(t) - oilaud(t-1)) + port_px.au_b_ecm_px*(pxstar_g(t-1) - pxl(t-1)));\n"
       "    end\n"
       "end\n"
       "fprintf('prices ROW SP.H2a: exports on DATA -- residual mean %+.3f sd %.3f %%/q\\n', mean(h2a_res_x(finx)), std(h2a_res_x(finx)));\n")
if 'X' in FAM: rep(F, "        chk_x1(t) = pix(t) - (port_px.au_rho_px*pix(t-1) + port_px.au_alpha_px*dpq(t) + wbar_x*Bq(t) ...\n"
       "                    + port_px.au_b_sr_px*(oilaud(t) - oilaud(t-1)) + port_px.au_b_ecm_px*(pxstar_g(t-1) - pxl(t-1)));\n",
       "        chk_x1(t) = pix(t) - (port_px.au_rho_px*pix(t-1) + port_px.au_alpha_px*dpq(t) + wbar_x*Bq(t) ...\n"
       "                    + port_px.au_b_sr_px*(oilaud(t) - oilaud(t-1)) + port_px.au_b_ecm_px*(pxstar_g(t-1) - pxl(t-1))) - h2a_res_x(t);   % ROW SP.H2a\n")
if 'X' in FAM: rep(F, "dbase.res_AU_PI_X   = dseries(zeros(size(pix)), dbase.dates(1), 'res_AU_PI_X');\n",
       "dbase.res_AU_PI_X   = dseries(h2a_res_x, dbase.dates(1), 'res_AU_PI_X');   % ROW SP.H2a: data minus the law\n")

# 6. dwelling.m: controls C3/C4 measure the RETIRED new-dwelling relative-price leg (it left the live target at row SP.L2); with the data's trending
#    relative price C4's unit heuristic fires on a leg the model no longer has. Retire C4 SELF-ASSERTING (it fails if the leg returns to the live target).
W = 'blocks/dwelling.m'
if not OVL: rep(W, "assert(std(pg_chk) < std(ig_chk2)/10, ...\n"
       "    ['dwelling ROW 2.3b (C4): sd((AU_P_IH_L - AU_P_C_L)/100) = %.5f is not FRACTION-scaled against sd(AU_I_GAP) = %.5f; ' ...\n"
       "     'au_ih_pnew assumes a fraction regressor'], std(pg_chk), std(ig_chk2));\n"
       "fprintf('dwelling ROW 2.3b: C3 live-law wedge to the belief-form history max %.4e (Check H ZIMIC); the leg max |.| %.4e, sd %.4e; C4 sd(gap) %.5f vs sd(AU_I_GAP)/10 %.5f PASS\\n', ...\n"
       "        c3_wedge_max, c3_leg_max, c3_leg_std, std(pg_chk), std(ig_chk2)/10);\n",
       "% ⭐ ROW SP.H2a (register §1.-917): C4 RETIRED, SELF-ASSERTING. The new-dwelling relative-price leg left the LIVE target at row SP.L2\n"
       "% (dwelling.mod: AU_IH_TARGET_tmp = AU_IH_O + au_ih_hat_w*AU_IH_HAT); C3/C4 above measure that retired law. On the actual dwelling IPD (row SP.H2a) the\n"
       "% relative price trends (+40 % over 1995-2026), so C4's unit heuristic fired on a leg the model does not have. If the leg ever returns, this fails and\n"
       "% C4 must be restored with a trend-aware unit test. [superseded 2026-10-19, row SP.H2a] assert(std(pg_chk) < std(ig_chk2)/10, ...).\n"
       "dw_live = regexp(fileread('dwelling.mod'), '(?m)^\\s*AU_IH_TARGET_tmp\\s*=[^;]*;', 'match', 'once');\n"
       "assert(~isempty(dw_live) && ~contains(dw_live, 'au_ih_pnew'), ...\n"
       "    'dwelling ROW SP.H2a: the new-dwelling relative-price leg is BACK in the live target -- restore control C4 (row 2.3b) with a trend-aware unit test');\n"
       "fprintf('dwelling ROW 2.3b/SP.H2a: C3 retired-law wedge max %.4e (the leg max |.| %.4e, sd %.4e); C4 RETIRED (leg not in the live target; sd(gap) %.5f)\\n', ...\n"
       "        c3_wedge_max, c3_leg_max, c3_leg_std, std(pg_chk));\n")
# 5. the lookup helper as its own function file (prices.m is a script)
if DRY: print('apply_SP_H2a: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2a: edited', root / rel)
(root / 'blocks' / 'h2a_pick.m').write_text(
    "function v = h2a_pick(col, k, kq)\n"
    "% h2a_pick -- ROW SP.H2a (register §1.-917): the value of a data column at quarter key kq (year*4 + quarter - 1), NaN if absent or empty.\n"
    "i = find(k == kq, 1);\n"
    "if isempty(i), v = NaN; return, end\n"
    "v = col(i); if ~isnumeric(v), v = str2double(v); end\n"
    "if isempty(v) || ~isfinite(v), v = NaN; end\n"
    "end\n", encoding='utf-8')
print('apply_SP_H2a: wrote', root / 'blocks' / 'h2a_pick.m')
