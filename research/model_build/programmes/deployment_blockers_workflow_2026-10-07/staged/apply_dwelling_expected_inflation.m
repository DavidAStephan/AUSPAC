function apply_dwelling_expected_inflation(modpath, root)
% apply_dwelling_expected_inflation -- ROW DW1 (register §1.-784; PREREG_DW1.md, candidate VE). The dwelling block's three real rates
% (AU_UC_TREND, AU_DLN_PH, AU_UC_H_GAP; ported from the reference's pi_au_gap) deflate the nominal rate by HEADLINE CPI inflation, so an
% imported-fuel rise with the nominal rate held LOWERS the perceived real rate and dwelling investment spikes (DISCLOSURES 11). The class
% (FR-BDF, ECB-MC) deflates real rates by EXPECTED inflation; AUSPAC's expected inflation is the insulated belief layer's AU_BS_PI_GAP.
% Each AU_PI_GAP read in the three terms becomes, in GAP FORM (DB5.3's construction),
%     au_dwei_on*(AU_BS_PI_GAP + X_AU_PIWEDGE) + (1 - au_dwei_on)*AU_PI_GAP          (contemporaneous; the lagged reads use X_AU_PIWEDGE_L
%                                                                                       and the (-1) states)
% X_AU_PIWEDGE(t) is the reference wedge AU_PI_GAP - AU_BS_PI_GAP of quarter t on the no-shock path; X_AU_PIWEDGE_L(t) the same of t-1
% (two columns, no exogenous lag -- DB5.3's X(t) = ref(t-1) convention). On history the wedge is the realised one (written into
% data/dbase_updated.mat here), so every term equals its headline form on history and no inverted residual moves; on the projection
% auspac_baseline fills both columns from ONE simulation with every gap-form term switched off, so the term equals its headline form along
% the no-shock path (C-Q1 = 0 by construction) and a shock moves the deflator only through expected inflation.
%   au_dwei_on = 1 (the gate auspac_baseline turns off for the reference simulation)
% Called by build_joint.m AND build_joint_pf.m right after apply_import_income_gap.
assert(nargin == 2 && isfile(modpath), 'apply_dwelling_expected_inflation: (modpath, root), modpath must exist');
txt = fileread(modpath);
assert(~contains(txt, 'X_AU_PIWEDGE'), 'apply_dwelling_expected_inflation: %s already carries the term', modpath);
lagD = '(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1))';
nowD = '(au_dwei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_dwei_on)*AU_PI_GAP)';
R = {'(1-au_rho_uc_tr)*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100', ['(1-au_rho_uc_tr)*(AU_I_GAP(-1)-' lagD ')/100']; ...
     '+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r',   ['+(AU_I_GAP(-1)-' lagD ')/100*au_alpha_ph_r']; ...
     '(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-AU_PI_GAP/100-AU_DLN_PH(-1)*au_c_eg_h', ['(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-' nowD '/100-AU_DLN_PH(-1)*au_c_eg_h']};
for k = 1:size(R, 1)
    assert(numel(strfind(txt, R{k, 1})) == 1, 'apply_dwelling_expected_inflation: anchor %d must occur exactly once in %s (found %d)', k, modpath, numel(strfind(txt, R{k, 1})));
    txt = strrep(txt, R{k, 1}, R{k, 2});
end
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])AU_BS_PI_GAP\s*=', 'once')), 'apply_dwelling_expected_inflation: AU_BS_PI_GAP has no equation in %s', modpath);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_dwei_on\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_dwelling_expected_inflation: the parameter was not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_PIWEDGE\n\tX_AU_PIWEDGE_L\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_dwelling_expected_inflation: the varexo were not declared');
asg = sprintf('au_dwei_on = 1;   // ROW DW1: the dwelling real rates read EXPECTED inflation in gap form (auspac_baseline sets 0 for the reference simulation)\n');
n0 = numel(txt); txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_dwelling_expected_inflation: the parameter was not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_dwelling_expected_inflation: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
% ---- the wedge's HISTORY: realised AU_PI_GAP - AU_BS_PI_GAP (the belief states are zero on history, so the wedge is the headline gap)
dbp = fullfile(root, 'data', 'dbase_updated.mat');
db = dseries(dbp); w = db.AU_PI_GAP.data;
if any(strcmp(db.name, 'AU_BS_PI_GAP')), b = db.AU_BS_PI_GAP.data; b(~isfinite(b)) = 0; w = w - b; end
w(~isfinite(w)) = 0;
db.X_AU_PIWEDGE = dseries(w, db.dates(1), 'X_AU_PIWEDGE');
db.X_AU_PIWEDGE_L = dseries([w(1); w(1:end-1)], db.dates(1), 'X_AU_PIWEDGE_L');
db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
fprintf('apply_dwelling_expected_inflation: %s -- dwelling real rates on expected inflation (gap form); wedge history written (%d rows, last %.6f)\n', modpath, numel(w), w(end));
end
