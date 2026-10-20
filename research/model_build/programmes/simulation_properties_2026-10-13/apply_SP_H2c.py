#!/usr/bin/env python3
"""apply_SP_H2c.py -- ROW SP.H2c (PREREG_SP_H2c.md; audit H2 under R272/R277): the CPI food and energy components and the consumption deflator on the
ABS data. In prices.m: food = 100*dlog CPI food (6401 20001); energy = 0.50 fuel (40081) + 0.35 electricity (40055) + 0.15 gas (115524), production's
estimation definition; the consumption deflator AU_PI_C = 100*dlog HFCE IPD (A2303940R). Levels re-accumulate; residuals = data minus the law on data
lags; res_AU_PI_AU_FOOD and res_AU_PI_AU_EN are ADDED to the laws (prices.mod); res_AU_PI_C = the data gap + the ROW N3.3 level-EC term.
Data: data/abs_cpi_components_q.csv (data/build_cpi_components_q.py). Requires SP.H2b. Usage: apply_SP_H2c.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2c: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM, PD = 'blocks/prices.m', 'blocks/prices.mod'
s0 = (root / PM).read_text(encoding='utf-8')
assert 'h2b_pi = @(col)' in s0, 'apply_SP_H2c: SP.H2b is not applied'
assert 'ROW SP.H2c' not in s0, 'apply_SP_H2c: sentinel present'

# ---- the CPI-component reader, beside H2b's
rep(PM, "h2b_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2b_T.(col), h2b_k, k), h2a_kr)))];\n",
        "h2b_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2b_T.(col), h2b_k, k), h2a_kr)))];\n"
        "% ⭐ ROW SP.H2c (register §1.-928, audit H2): the CPI COMPONENTS the food and energy laws stand for -- ABS 6401, eight capitals, original; the quarterly\n"
        "% dataflow ends 2025Q3 and ABS:CPI(2.0.0)'s quarterly growth is spliced on (data/build_cpi_components_q.py -> data/abs_cpi_components_q.csv).\n"
        "h2c_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_cpi_components_q.csv'), 'TextType', 'string'), ...\n"
        "                   'abs_cpi_components_q.csv');\n"
        "h2c_k = str2double(extractBefore(h2c_T.date, 'Q'))*4 + str2double(extractAfter(h2c_T.date, 'Q')) - 1;\n"
        "h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];\n")

# ---- FOOD and ENERGY (STAGE 2), before the NaN mask
rep(PM, "pien(~finef) = NaN; penl(~finef) = NaN; pifd(~finef) = NaN; pfdl(~finef) = NaN;\n",
        "% ⭐ ROW SP.H2c: DATA OVERLAY -- food = 100*dlog CPI food (20001); energy = 0.50 automotive fuel (40081) + 0.35 electricity (40055) + 0.15 gas (115524),\n"
        "% the definition production estimated the energy law on (data/pac_blocks/estimate_cpi_components.m:33). Levels re-accumulate from the seeds (the launch\n"
        "% EC disequilibrium stays exactly zero, EF-C4); the laws (which had NO residual) carry res = data minus the law on data lags.\n"
        "% [superseded 2026-10-20, row SP.H2c] the ported laws with no residual.\n"
        "h2c_fd = h2c_pi('food'); h2c_en = 0.50*h2c_pi('fuel') + 0.35*h2c_pi('elec') + 0.15*h2c_pi('gas');\n"
        "h2c_res_fd = zeros(size(pifd)); h2c_res_en = zeros(size(pien));\n"
        "for t = i0ef+1:numel(Bq)\n"
        "    if finef(t) && finef(t-1)\n"
        "        assert(isfinite(h2c_fd(t)) && isfinite(h2c_en(t)), 'prices ROW SP.H2c: a CPI component is missing at %s, inside the laws'' range', char(dbase.dates(t)));\n"
        "        h2c_res_en(t) = h2c_en(t) - (Bq(t) + port_ef.au_en_rho*(pien(t-1) - Bq(t)) ...\n"
        "                + (1 - port_ef.au_en_rho)*((enstar(t) - enstar(t-1)) + port_ef.au_en_omega*(psl(t) - psl(t-1)) - Bq(t)) ...\n"
        "                + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1)));\n"
        "        h2c_res_fd(t) = h2c_fd(t) - (Bq(t) + port_ef.au_food_rho*(pifd(t-1) - Bq(t)) ...\n"
        "                + (1 - port_ef.au_food_rho)*((fdstar(t) - fdstar(t-1)) - Bq(t)) ...\n"
        "                + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1)));\n"
        "        pien(t) = h2c_en(t); penl(t) = penl(t-1) + (pien(t) - Bq(t)) + port_pib.au_piss_au;\n"
        "        pifd(t) = h2c_fd(t); pfdl(t) = pfdl(t-1) + (pifd(t) - Bq(t)) + port_pib.au_piss_au;\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H2c: CPI food and energy on DATA -- residual mean %+.3f / %+.3f, sd %.3f / %.3f %%/q\\n', mean(h2c_res_fd(finef)), ...\n"
        "        mean(h2c_res_en(finef)), std(h2c_res_fd(finef)), std(h2c_res_en(finef)));\n"
        "pien(~finef) = NaN; penl(~finef) = NaN; pifd(~finef) = NaN; pfdl(~finef) = NaN;\n")
rep(PM, "dbase.AU_P_FOOD_L      = dseries(pfdl,   dbase.dates(1), 'AU_P_FOOD_L');\n",
        "dbase.AU_P_FOOD_L      = dseries(pfdl,   dbase.dates(1), 'AU_P_FOOD_L');\n"
        "dbase.res_AU_PI_AU_EN   = dseries(h2c_res_en, dbase.dates(1), 'res_AU_PI_AU_EN');     % ROW SP.H2c: data minus the law\n"
        "dbase.res_AU_PI_AU_FOOD = dseries(h2c_res_fd, dbase.dates(1), 'res_AU_PI_AU_FOOD');   % ROW SP.H2c: data minus the law\n")
rep(PM, "                 + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1)) );\n",
        "                 + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1)) ) - h2c_res_en(t);   % ROW SP.H2c: + its residual\n")
rep(PM, "                 + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1)) );\n",
        "                 + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1)) ) - h2c_res_fd(t);   % ROW SP.H2c: + its residual\n")

# ---- the CONSUMPTION DEFLATOR (STAGE 3a), after its NaN mask, before core and the aggregate read it
rep(PM, "pic(~finag) = NaN;\npicore = pic;",
        "pic(~finag) = NaN;\n"
        "% ⭐ ROW SP.H2c: DATA OVERLAY -- AU_PI_C = 100*dlog of the 5206 HFCE IPD (A2303940R); the residual on history = data minus the law on data lags, and\n"
        "% res_AU_PI_C (below) adds it to the ROW N3.3 level-EC term. AU_P_C_L then accumulates the data. [superseded 2026-10-20, row SP.H2c] the law history.\n"
        "if isempty(which('get_series')), addpath(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data')); end   % as build_dbase.m:240\n"
        "[h2c_hd, h2c_hv] = get_series('A2303940R'); h2c_hk = year(h2c_hd)*4 + quarter(h2c_hd) - 1;\n"
        "h2c_ipd = nan(size(Bq)); [h2c_tf, h2c_lo] = ismember(h2a_kr, h2c_hk); h2c_ipd(h2c_tf) = h2c_hv(h2c_lo(h2c_tf));\n"
        "h2c_c = [NaN; 100*diff(log(h2c_ipd))]; h2c_res_c = zeros(size(pic));\n"
        "for t = i0ag+1:numel(Bq)\n"
        "    if finag(t)\n"
        "        assert(isfinite(h2c_c(t)), 'prices ROW SP.H2c: the HFCE IPD is missing at %s, inside AU_PI_C''s range', char(dbase.dates(t)));\n"
        "        h2c_res_c(t) = h2c_c(t) - (pval('au_pc_rho')*pic(t-1) ...\n"
        "               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) + pval('au_pc_w_nmk')*pig(t) ) ...\n"
        "                                           + pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*gst(t));\n"
        "        pic(t) = h2c_c(t);\n"
        "    end\n"
        "end\n"
        "fprintf('prices ROW SP.H2c: consumption deflator on DATA -- residual (data part) mean %+.3f sd %.3f %%/q\\n', mean(h2c_res_c(finag)), std(h2c_res_c(finag)));\n"
        "picore = pic;")
rep(PM, "               + pval('au_pc_gst')*gst(t) );\n    end\nend\nag1 = ag1(isfinite(ag1));",
        "               + pval('au_pc_gst')*gst(t) ) - h2c_res_c(t);   % ROW SP.H2c: + its residual (data part)\n    end\nend\nag1 = ag1(isfinite(ag1));")
rep(PM, "dbase.res_AU_PI_C = dseries(respc_n33, dbase.dates(1), 'res_AU_PI_C');\n",
        "dbase.res_AU_PI_C = dseries(respc_n33 + h2c_res_c, dbase.dates(1), 'res_AU_PI_C');   % ROW SP.H2c: the data gap + the N3.3 level-EC term\n")
rep(PM, "assert(max(abs(dbase.res_AU_PI_C.data - respc_n33)) == 0 && max(abs(dbase.res_AU_PI_AU_CORE.data)) == 0, ...",
        "assert(max(abs(dbase.res_AU_PI_C.data - (respc_n33 + h2c_res_c))) == 0 && max(abs(dbase.res_AU_PI_AU_CORE.data)) == 0, ...   % ROW SP.H2c: + the data gap")

# ---- prices.mod: the two new residuals
rep(PD, "              + au_en_ecm*(AU_P_EN_STAR_L(-1) - (1 - au_en_omega)*AU_P_STAR_L(-1) - AU_P_EN_L(-1));\n",
        "              + au_en_ecm*(AU_P_EN_STAR_L(-1) - (1 - au_en_omega)*AU_P_STAR_L(-1) - AU_P_EN_L(-1))\n"
        "  // ROW SP.H2c (register §1.-928): the residual that carries the CPI energy data on history; zero in simulation\n"
        "              + res_AU_PI_AU_EN;\n")
rep(PD, "                + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_FOOD_L(-1));\n",
        "                + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_FOOD_L(-1))\n"
        "  // ROW SP.H2c (register §1.-928): the residual that carries the CPI food data on history; zero in simulation\n"
        "                + res_AU_PI_AU_FOOD;\n")
rep(PD, "res_AU_PI_G\nres_AU_PI_Q_M\n", "res_AU_PI_G\nres_AU_PI_Q_M\nres_AU_PI_AU_EN\nres_AU_PI_AU_FOOD\n")

if DRY: print('apply_SP_H2c: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2c: edited', root / rel)
