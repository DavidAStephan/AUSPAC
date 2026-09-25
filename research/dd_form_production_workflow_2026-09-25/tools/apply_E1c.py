#!/usr/bin/env python3
"""apply_E1c.py -- ROW E1-c (register 1.-606): R89 on the consumption PAC host. The EC speed and the lag are re-estimated by
pac.estimate.nls in the host's own equation, every other leg (b3_c, alpha_c_wb, the cash-flow legs, the composite target's PV weights)
held at its live value; an insignificant speed keeps its ported value and the other is re-fitted CONDITIONAL on it (E1-m's two-step);
adoption iff |t| >= 1.96. The PAC expectation is re-updated at the final values. alpha_c_r = 0 (load-bearing) is not touched.
Usage: python3 apply_E1c.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-c (register 1.-606)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1c: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1c: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1c: edited {rel} ({len(pairs)} anchors)')
A1 = "pac.initialize('pac_consumption');\npac.update.expectation('pac_consumption');\n"
NLS = A1 + """
% ---- """ + SENT + """: R89. EC and lag by NLS in the host's own equation, every other leg held live; two-step if one is
% insignificant (hold it at its ported value, re-fit the other conditional on it); adoption iff |t| >= 1.96; expectation re-updated.
global oo_
cNm = {'au_ecm_pac_consumption', 'au_hh_cor_pac_L1'}; cPort = [port.au_ecm_pac_consumption, port.au_hh_cor_pac_L1];
cVars = {'AU_HH_COR', 'AU_HH_TARGET', 'AU_Y_GAP', 'AU_WB_L', 'AU_DSR_GAP', 'AU_DEP_INC_GAP', 'AU_TR_H_REAL_GAP'};   % the host's explicit regressors
cMiss = cVars(~ismember(cVars, dbase.name)); assert(isempty(cMiss), 'consumption ROW E1-c: host regressor(s) not on dbase: %s', strjoin(cMiss, ', '));
cOk = true(dbase.nobs, 1); for k = 1:numel(cVars), cOk = cOk & isfinite(dbase.(cVars{k}).data); end
cF = find(cOk); assert(numel(cF) > 60 && all(diff(cF) == 1), 'consumption ROW E1-c: the host regressors are not finite on one contiguous span');
rangeC = max(dbase.dates(cF(1)) + 3, dates('1996Q2')):dbase.dates(cF(end));   % +3: the host reads up to (-2) of a differenced series
cGet = @(fld, nm) oo_.pac.pac_consumption.(fld)(strcmp(oo_.pac.pac_consumption.parnames, nm));
pac.estimate.nls('AU_CONSUMPTION_PAC', struct(cNm{1}, cPort(1), cNm{2}, cPort(2)), dbase, rangeC, 'annealing');
cJ = [cGet('estimator', cNm{1}), cGet('estimator', cNm{2})]; tJ = [cGet('student', cNm{1}), cGet('student', cNm{2})];
assert(numel(cJ) == 2 && all(isfinite(tJ)), 'consumption ROW E1-c: the joint NLS did not return both speeds');
cB = cJ; cT = tJ; cSig = abs(tJ) >= 1.96; cLbl = {'joint NLS', 'joint NLS'};
if any(cSig) && ~all(cSig)
    j = find(cSig); i0 = find(~cSig);
    set_param_value(cNm{i0}, cPort(i0)); pac.update.expectation('pac_consumption');
    pac.estimate.nls('AU_CONSUMPTION_PAC', struct(cNm{j}, cJ(j)), dbase, rangeC, 'annealing');
    cB(j) = cGet('estimator', cNm{j}); cT(j) = cGet('student', cNm{j}); cSig(j) = abs(cT(j)) >= 1.96;
    cLbl{j} = 'NLS conditional on the held speed';
end
cLive = cPort; cLive(cSig) = cB(cSig);
cTag = {sprintf('b0_c, ported (ROW E1-c: %s %+.4f, t %.2f < 1.96)', cLbl{1}, cB(1), cT(1)), sprintf('b1_c, ported (ROW E1-c: %s %+.4f, t %.2f < 1.96)', cLbl{2}, cB(2), cT(2))};
for i = 1:2
    set_param_value(cNm{i}, cLive(i));
    if cSig(i), cTag{i} = sprintf('ESTIMATED (ROW E1-c, R89: %s in the host''s equation, other legs held, t %.2f)', cLbl{i}, cT(i)); end
end
port.au_ecm_pac_consumption = cLive(1); port.au_hh_cor_pac_L1 = cLive(2);
pac.update.expectation('pac_consumption');
assert(abs(pval(cNm{1}) - cLive(1)) < 1e-12 && abs(pval(cNm{2}) - cLive(2)) < 1e-12, 'consumption ROW E1-c: the final speeds did not stick');
"""
edit('blocks/consumption.m', [
    (A1, NLS, 1, 'NLS after the expectation update'),
    ("for fn = fieldnames(port)'\n    fprintf(fid, '  %-28s = %+.16f\\n', fn{1}, pval(fn{1}));\nend\n",
     "for fn = fieldnames(port)'\n    if any(strcmp(fn{1}, cNm)), continue, end   % " + SENT + ": the two speeds print below with their own tags\n"
     "    fprintf(fid, '  %-28s = %+.16f\\n', fn{1}, pval(fn{1}));\nend\n"
     "for i = 1:2, fprintf(fid, '  %-28s = %+.16f   <- %s\\n', cNm{i}, pval(cNm{i}), cTag{i}); end   % " + SENT + "\n"
     "fprintf(fid, 'NLS (ROW E1-c) -- joint: EC %+.6f (t %.2f), lag %+.6f (t %.2f); after the two-step: EC %+.6f (t %.2f), lag %+.6f (t %.2f); range %s..%s\\n', cJ(1), tJ(1), cJ(2), tJ(2), cB(1), cT(1), cB(2), cT(2), char(rangeC(1)), char(rangeC(end)));\n", 1, 'report'),
])
print('apply_E1c: done')
