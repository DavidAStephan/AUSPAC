#!/usr/bin/env python3
"""apply_SP_M1c.py -- ROW SP.M1c (PREREG_SP_M1c.md): household transfer income AU_TR_H_REAL_GAP on data -- real social assistance benefits (5206 A2302919C over the
HFCE IPD) less the economy's real trend, re-centred at launch (the property-income convention, ROW IG7c2), overlaid INSIDE the F7 loop so saving and income
read it; res_AU_TR_H = data minus the law. Usage: apply_SP_M1c.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M1c: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/fiscal.m'
assert 'ROW SP.M1c' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M1c: sentinel present'
rep(FM, "prflow = prraw - prlaunch;\n",
        "prflow = prraw - prlaunch;\n"
        "% ⭐ ROW SP.M1c (register §1.-936): the TRANSFER-income flow on data -- 5206 social assistance benefits (A2302919C) at consumption prices (HFCE IPD),\n"
        "% less the same real trend as property income, re-centred at its launch value (the IG7c2 convention); overlaid in the loop below.\n"
        "if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end\n"
        "[m1c_td, m1c_tv] = get_series('A2302919C'); [m1c_hd, m1c_hv] = get_series('A2303940R');\n"
        "m1c_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1c_kr = m1c_q1(1)*4 + m1c_q1(2) - 1 + (0:nT-1)';\n"
        "m1c_al = @(d, v) arrayfun(@(k) h2a_pick(v, year(d)*4 + quarter(d) - 1, k), m1c_kr);\n"
        "m1c_raw = log(m1c_al(m1c_td, m1c_tv) ./ (m1c_al(m1c_hd, m1c_hv)/100)) - prtrend;\n"
        "m1c_l = find(isfinite(m1c_raw(1:f7t1)), 1, 'last'); trflow = m1c_raw - m1c_raw(m1c_l); trflow(m1c_l+1:end) = trflow(m1c_l);\n"
        "assert(all(isfinite(trflow(q0:f7t1))), 'fiscal ROW SP.M1c: the transfer flow is not finite over the household window');\n"
        "trh(q0) = trflow(q0); m1c_res = zeros(nT, 1);\n")
rep(FM, "            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n",
        "            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n"
        "    m1c_res(t) = trflow(t) - trh(t); trh(t) = trflow(t);   % ROW SP.M1c: the data, its law's residual\n")
rep(FM, "f7names = {'AU_I_DEP_GAP',idep; 'AU_DEP_INC_GAP',depi; 'AU_BLR_HAT',blr; 'AU_MAPI_HAT',mapi; ...\n",
        "fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));\n"
        "f7names = {'AU_I_DEP_GAP',idep; 'AU_DEP_INC_GAP',depi; 'AU_BLR_HAT',blr; 'AU_MAPI_HAT',mapi; ...\n")
rep(FM, "dbase.res_AU_FW = dseries(m1a_rf, dbase.dates(1), 'res_AU_FW'); dbase.res_AU_WEALTH = dseries(m1a_rw, dbase.dates(1), 'res_AU_WEALTH');\n",
        "dbase.res_AU_FW = dseries(m1a_rf, dbase.dates(1), 'res_AU_FW'); dbase.res_AU_WEALTH = dseries(m1a_rw, dbase.dates(1), 'res_AU_WEALTH');\n"
        "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n")
if DRY: print('apply_SP_M1c: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M1c: edited', root / rel)
