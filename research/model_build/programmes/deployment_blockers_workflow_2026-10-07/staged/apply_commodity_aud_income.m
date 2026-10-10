function apply_commodity_aud_income(modpath, root)
% apply_commodity_aud_income -- ROW CN1 v3 (register §1.-785; PREREG_CN1.md). AU_PCOM_L is a REAL world commodity price (the reference's
% "observed real price"), but the three Australian-dollar income objects read it with no exchange-rate conversion, so an appreciation leaves
% AUD mining revenue untouched. The real AUD commodity price is the real world price times the REAL exchange rate, so in GAP form (DB5.3 / DW1's
% construction) each object now reads
%     AU_PCOM_L + au_cnx_on*(AU_S_GAP + AU_S_BAR - X_AU_SREF)/100   (the log real exchange rate in percent, up = depreciation; /100 the bridge)
% in AU_CF_IBM_GAP (mining cash flow -> the mining PAC target) only (v3; outward income and GNI stay on the world price). v1 used the NOMINAL rate AU_E_L and broke long-run neutrality to a permanent inflation-target shift (LR4, the live
% mini, 2026-10-10): a nominal level shift became a permanent real-income change. X_AU_SREF is the reference real exchange rate: on history
% AU_S_GAP + AU_S_BAR itself (written into data/dbase_updated.mat here, so the term is zero on history and no estimate or inverted residual
% moves); on the projection auspac_baseline fills it from its all-gap-terms-off no-shock simulation, so the term is zero along the no-shock
% path (C-Q1 = 0 by construction).   au_cnx_on = 1 (the gate auspac_baseline turns off for the reference simulation).
% Called by build_joint.m AND build_joint_pf.m right after apply_dwelling_expected_inflation.
assert(nargin == 2 && isfile(modpath), 'apply_commodity_aud_income: (modpath, root), modpath must exist');
txt = fileread(modpath);
assert(~contains(txt, 'X_AU_SREF'), 'apply_commodity_aud_income: %s already carries the term', modpath);
cv = '(AU_PCOM_L+au_cnx_on*(AU_S_GAP+AU_S_BAR-X_AU_SREF)/100)';
% v3 (register §1.-785): ONLY the mining cash flow is converted. v2 also converted outward income and GNI, and was KILLED by the landing
% battery (the outward-income leg fed every real-exchange-rate swing into the slowly-reverting NFA stock: D0 LR3 NFA rows, PF walls W2/W3e).
R = {'AU_PCOM_L*(1-au_s_rent_m)',                        [cv '*(1-au_s_rent_m)']};
for k = 1:size(R, 1)
    assert(numel(strfind(txt, R{k, 1})) == 1, 'apply_commodity_aud_income: anchor %d must occur exactly once in %s (found %d)', k, modpath, numel(strfind(txt, R{k, 1})));
    txt = strrep(txt, R{k, 1}, R{k, 2});
end
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cnx_on\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the parameter was not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_SREF\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the varexo was not declared');
asg = sprintf('au_cnx_on = 1;   // ROW CN1: AUD commodity income converts the real world price by the real-exchange-rate deviation (gap form; auspac_baseline sets 0 for the reference simulation)\n');
n0 = numel(txt); txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the parameter was not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_commodity_aud_income: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
dbp = fullfile(root, 'data', 'dbase_updated.mat');
db = dseries(dbp); e = db.AU_S_GAP.data + db.AU_S_BAR.data; e(~isfinite(e)) = 0;
db.X_AU_SREF = dseries(e, db.dates(1), 'X_AU_SREF');
db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
fprintf('apply_commodity_aud_income: %s -- AUD commodity income in gap form (real exchange rate); X_AU_SREF history = AU_S_GAP + AU_S_BAR (%d rows, last %.4f)\n', modpath, numel(e), e(end));
end
