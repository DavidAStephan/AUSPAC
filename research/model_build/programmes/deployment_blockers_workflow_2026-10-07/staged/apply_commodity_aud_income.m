function apply_commodity_aud_income(modpath, root)
% apply_commodity_aud_income -- ROW CN1 (register §1.-785; PREREG_CN1.md). In simulation AU_PCOM_L is a FOREIGN-CURRENCY world price (fuel,
% oil, the mining deflator and tradables CPI add AU_E_L to it), but the three Australian-dollar income objects read it unconverted, so an
% appreciation leaves AUD mining revenue untouched. In GAP form (DB5.3 / DW1's construction) each of them now reads
%     AU_PCOM_L + au_cnx_on*(AU_E_L - X_AU_EREF)/100           (AU_E_L percent, up = depreciation; the /100 is the visible bridge)
% in: AU_CF_IBM_GAP (mining cash flow -> the mining PAC target), AU_INC_OUT_GAP (foreign-owned outward income -> NFA, current account),
% AU_GNI_GAP (reporting). X_AU_EREF is the reference exchange rate: on history AU_E_L itself (written into data/dbase_updated.mat here, so
% the term is zero on history and no estimate or inverted residual moves); on the projection auspac_baseline fills it from its all-gap-terms
% -off no-shock simulation, so the term is zero along the no-shock path (C-Q1 = 0 by construction) and only a shock's exchange-rate deviation
% converts the world price into AUD.   au_cnx_on = 1 (the gate auspac_baseline turns off for the reference simulation).
% Called by build_joint.m AND build_joint_pf.m right after apply_dwelling_expected_inflation.
assert(nargin == 2 && isfile(modpath), 'apply_commodity_aud_income: (modpath, root), modpath must exist');
txt = fileread(modpath);
assert(~contains(txt, 'X_AU_EREF'), 'apply_commodity_aud_income: %s already carries the term', modpath);
cv = '(AU_PCOM_L+au_cnx_on*(AU_E_L-X_AU_EREF)/100)';
R = {'AU_PCOM_L*(1-au_s_rent_m)',                        [cv '*(1-au_s_rent_m)']; ...
     '100*(AU_PCOM_L-au_pcom_norm)+100*AU_QM_GAP',       ['100*(' cv '-au_pcom_norm)+100*AU_QM_GAP']; ...
     '(AU_PCOM_L-au_pcom_norm)*100*au_w_x_res*au_w_x',   ['(' cv '-au_pcom_norm)*100*au_w_x_res*au_w_x']};
for k = 1:size(R, 1)
    assert(numel(strfind(txt, R{k, 1})) == 1, 'apply_commodity_aud_income: anchor %d must occur exactly once in %s (found %d)', k, modpath, numel(strfind(txt, R{k, 1})));
    txt = strrep(txt, R{k, 1}, R{k, 2});
end
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cnx_on\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the parameter was not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_EREF\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the varexo was not declared');
asg = sprintf('au_cnx_on = 1;   // ROW CN1: AUD commodity income converts the world price by the exchange-rate deviation (gap form; auspac_baseline sets 0 for the reference simulation)\n');
n0 = numel(txt); txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_commodity_aud_income: the parameter was not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_commodity_aud_income: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
dbp = fullfile(root, 'data', 'dbase_updated.mat');
db = dseries(dbp); e = db.AU_E_L.data; e(~isfinite(e)) = 0;
db.X_AU_EREF = dseries(e, db.dates(1), 'X_AU_EREF');
db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
fprintf('apply_commodity_aud_income: %s -- AUD commodity income in gap form; X_AU_EREF history = AU_E_L (%d rows, last %.4f)\n', modpath, numel(e), e(end));
end
