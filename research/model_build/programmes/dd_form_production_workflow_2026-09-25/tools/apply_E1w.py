#!/usr/bin/env python3
"""apply_E1w.py -- ROW E1-w (register 1.-605): R89 on the wage host (growth-form ECM, no PAC expectation). The lag is fitted by OLS
in the compiled equation's form UNDER DYNAMIC HOMOGENEITY (au_w_anchor = au_w_prod_sr = 1 - au_w_pac_L1, production's own restriction,
kept); the EC speed au_ecm_pac_w = lambda_rw_lvl is a CLOSED item (register 5) and is held, as are the slope, the rw-gap and the spill
legs. Adopted iff |t| >= 1.96; the two homogeneity legs then move with it.
Usage: python3 apply_E1w.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-w (register 1.-605)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1w: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1w: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1w: edited {rel} ({len(pairs)} anchors)')
COND = """
% ---- """ + SENT + """: R89. The lag by OLS in the equation's form under dynamic homogeneity (anchor = prod = 1 - lag);
% lambda_rw_lvl is CLOSED and held, as are kappa, the rw-gap and the spill legs. Classical s.e.; adopted iff |t| >= 1.96.
dlw = @(r) log(dbase.AU_W(r).data) - log(dbase.AU_W(r-1).data);
nomW = @(r) dbase.AU_PIBAR(r).data/100 + dbase.AU_PROD_LAB(r).data - dbase.AU_PROD_LAB(r-1).data;
impW = -pval('au_w_kappa')*dbase.AU_PV_U(rangeOLS).data/100 - pval('au_w_rw_gap')*(dbase.AU_RW_L(rangeOLS-1).data - dbase.AU_RW_L(rangeOLS-2).data) ...
       - pval('au_ecm_pac_w')*dbase.AU_RW_L(rangeOLS-1).data ...
       + pval('au_wage_mspill')*(log(dbase.AU_IB_M(rangeOLS).data) - log(dbase.AU_IB_M(rangeOLS-1).data) - pval('au_g_km')/100 - dbase.AU_DLN_KM(rangeOLS).data);
yW = dlw(rangeOLS) - nomW(rangeOLS) - impW; xW = dlw(rangeOLS-1) - nomW(rangeOLS);
kW = isfinite(yW) & isfinite(xW); yW = yW(kW); xW = xW(kW);
bW = xW \\ yW; eW = yW - xW*bW; tW = bW / sqrt(((eW'*eW)/(numel(yW) - 1))/(xW'*xW));
assert(numel(yW) > 40 && isfinite(tW), 'wages ROW E1-w: the OLS did not return');
wTag = sprintf('lambda_w, ported (ROW E1-w: OLS %+.4f, t %.2f < 1.96)', bW, tW);
if abs(tW) >= 1.96
    port_w.au_w_pac_L1 = bW; port_w.au_w_anchor = 1 - bW; port_w.au_w_prod_sr = 1 - bW;
    for fn = {'au_w_pac_L1', 'au_w_anchor', 'au_w_prod_sr'}, set_param_value(fn{1}, port_w.(fn{1})); end
    wTag = sprintf('ESTIMATED (ROW E1-w, R89: OLS in the equation''s form under dynamic homogeneity, t %.2f, T %d)', tW, numel(yW));
end
port_ok = true;
for fn = fieldnames(port_w)', port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12; end
"""
edit('blocks/wages.m', [
    ("dbase.res_AU_W = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_W');\n",
     "dbase.res_AU_W = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_W');\n" + COND, 1, 'conditional OLS'),
    ("fprintf(fid, '  %-24s = %+.10f   <- lambda_w       (lagged own wage inflation)\\n', 'au_w_pac_L1', pval('au_w_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_w_pac_L1', pval('au_w_pac_L1'), wTag);   % " + SENT, 1, 'L1 line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w-gamma_w) on AU_PIBAR/100  [%%/q -> fraction]\\n', 'au_w_anchor', pval('au_w_anchor'));",
     "fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 (dynamic homogeneity, gamma_w = 0) on AU_PIBAR/100  [%%/q -> fraction]\\n', 'au_w_anchor', pval('au_w_anchor'));   % " + SENT, 1, 'anchor line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w) on diff(AU_PROD_LAB) = dln_prod (ROW 11.26: labour-augmenting trend)\\n', 'au_w_prod_sr', pval('au_w_prod_sr'));",
     "fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 on diff(AU_PROD_LAB) = dln_prod (ROW 11.26: labour-augmenting trend)\\n', 'au_w_prod_sr', pval('au_w_prod_sr'));   % " + SENT, 1, 'prod line'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-w) : %s\\n', string(port_ok));\n"
     "fprintf(fid, 'OLS (ROW E1-w) -- under homogeneity, EC lambda_rw_lvl %.4f held (closed): lag %+.6f (t %.2f), T %d\\n', pval('au_ecm_pac_w'), bW, tW, numel(yW));", 1, 'report'),
])
print('apply_E1w: done')
