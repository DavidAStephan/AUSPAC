#!/usr/bin/env python3
"""apply_E1m.py -- ROW E1-m (register 1.-603): R89 on the import host (not a PAC host; production's growth-form ECM). The EC speed and the
lag are fitted by OLS in the compiled equation's form (the demand leg dIAD - G_IAD 1:1, the unit elasticity inside AU_M_O, no constant);
a speed with |t| < 1.96 keeps its ported value and the other is re-fitted CONDITIONAL on it (E1-ih's two-step). Adoption iff |t| >= 1.96.
Usage: python3 apply_E1m.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-m (register 1.-603)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1m: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1m: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1m: edited {rel} ({len(pairs)} anchors)')
COND = """
% ---- """ + SENT + """: R89. Both speeds fitted by OLS in the equation's own form (classical s.e., dyn_ols's convention);
% an insignificant one keeps its ported value and the other is re-fitted conditional on it. Adoption iff |t| >= 1.96.
lmE = log(dbase.AU_M(rangeOLS).data); lmL = log(dbase.AU_M(rangeOLS-1).data); lmL2 = log(dbase.AU_M(rangeOLS-2).data); gmE = pval('au_g_m')/100;
yE = (lmE - lmL) - gmE - (dbase.AU_IAD_L(rangeOLS).data - dbase.AU_IAD_L(rangeOLS-1).data - dbase.AU_G_IAD(rangeOLS).data);
XE = [dbase.AU_M_O(rangeOLS-1).data - lmL, (lmL - lmL2) - gmE];
kE = isfinite(yE) & all(isfinite(XE), 2); yE = yE(kE); XE = XE(kE, :);
bE = XE \\ yE; eE = yE - XE*bE; tE = bE ./ sqrt(diag(((eE'*eE)/(numel(yE) - 2))*inv(XE'*XE)));
assert(numel(yE) > 40 && all(isfinite(tE)), 'imports ROW E1-m: the OLS did not return');
liveE = [port_m.au_ecm_pac_m; port_m.au_m_pac_L1]; sigE = abs(tE) >= 1.96; bC = bE; tC = tE;
if any(sigE) && ~all(sigE)   % the two-step: hold the insignificant speed, re-fit the other conditional on it
    j = find(sigE); i0 = find(~sigE); yC = yE - XE(:, i0)*liveE(i0); xC = XE(:, j);
    bj = xC \\ yC; ej = yC - xC*bj; tj = bj / sqrt(((ej'*ej)/(numel(yC) - 1))/(xC'*xC)); bC(j) = bj; tC(j) = tj;
    sigE(j) = abs(tj) >= 1.96;
end
tagN = {'joint OLS', 'joint OLS'}; if any(abs(tE) >= 1.96) && ~all(abs(tE) >= 1.96), tagN(abs(tE) >= 1.96) = {'OLS conditional on the held speed'}; end
mTag = {sprintf('b0_m_ne, ported (ROW E1-m: %s %+.4f, t %.2f < 1.96)', tagN{1}, bC(1), tC(1)), sprintf('b1_m_ne, ported (ROW E1-m: %s %+.4f, t %.2f < 1.96)', tagN{2}, bC(2), tC(2))};
mNm = {'au_ecm_pac_m', 'au_m_pac_L1'};
for i = 1:2
    if sigE(i)
        port_m.(mNm{i}) = bC(i); set_param_value(mNm{i}, bC(i));
        mTag{i} = sprintf('ESTIMATED (ROW E1-m, R89: OLS in the equation''s form%s, t %.2f, T %d)', repmat(' conditional on the held speed', 1, ~all(sigE) && any(sigE)), tC(i), numel(yE));
    end
end
port_ok = true;
for fn = fieldnames(port_m)', port_ok = port_ok && abs(pval(fn{1}) - port_m.(fn{1})) < 1e-12; end
"""
edit('blocks/imports.m', [
    ("dbase.res_AU_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_M');\n",
     "dbase.res_AU_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_M');\n" + COND, 1, 'conditional OLS'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b0_m_ne (EC speed on the log gap; the old NLS estimate was 0.0639)\\n', 'au_ecm_pac_m', pval('au_ecm_pac_m'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ecm_pac_m', pval('au_ecm_pac_m'), mTag{1});   % " + SENT, 1, 'EC line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b1_m_ne on (dlog M(-1) - g_m/100)\\n', 'au_m_pac_L1', pval('au_m_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_m_pac_L1', pval('au_m_pac_L1'), mTag{2});   % " + SENT, 1, 'L1 line'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the speeds per ROW E1-m) : %s\\n', string(port_ok));\n"
     "fprintf(fid, 'OLS (ROW E1-m) -- joint: EC %+.6f (t %.2f), lag %+.6f (t %.2f); after the two-step: EC %+.6f (t %.2f), lag %+.6f (t %.2f); T %d\\n\\n', bE(1), tE(1), bE(2), tE(2), bC(1), tC(1), bC(2), tC(2), numel(yE));", 1, 'report'),
])
print('apply_E1m: done')
