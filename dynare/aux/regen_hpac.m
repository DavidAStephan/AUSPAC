% regen_hpac.m — regenerate the five frozen h_pac vectors from the aux belief-VAR
% generators (run AFTER syncing speeds/lambda_i/psi_qm to production — audit H1).
% Each aux_*.mod calls pac.initialize/update/print itself; the h vector lands in
% aux_*/model/pac-expectations/pac_*-parameters.inc. patch_hpac.m (matlab -batch
% "patch_hpac('--write')") splices the values into au_pac.mod.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
mods = {'aux_consumption'; 'aux_housing_inv'; 'aux_employment_nm'; 'aux_business_inv_nm'; 'aux_pQ_nm'; 'aux_business_inv_m'};
for i = 1:numel(mods)
    fprintf('\n=== regenerating %s ===\n', mods{i});
    eval(['dynare ' mods{i} '.mod nograph']);
end
fprintf('\nall 5 aux generators regenerated.\n');
