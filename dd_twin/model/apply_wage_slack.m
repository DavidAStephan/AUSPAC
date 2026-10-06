function apply_wage_slack(modpath, root, form)
% apply_wage_slack -- ROW N1.15 (2026-09-22, register 1.-513): ECB-MC's WAGE-SLACK FORM IN THE BASE MODEL, so R0 and HY carry the SAME wage
% equation MCE has carried since N2.2g (R74). SHARED by build_joint.m and build_joint_pf.m: two aggregate() sites that must agree (row 12.7).
%   form = 'ecbmc' (DEFAULT)  AU_PV_U = (1-beta_w)*AU_U_GAP(-1)/100   -- a CURRENT LAGGED unemployment gap (ECBMC_APPENDIX_E_F_REFERENCE.md:318)
%   form = 'pv'               the block's belief-VAR present-value literal is LEFT AS AGGREGATED (the control; production's REGIME=0 form)
% WHY. MEASURED in R0 (r0_supply_diag, 100 bp one-quarter tightening, research/model_build/programmes/dd_form_closeout_2026-09-22/): under the PV literal wage inflation
% falls -0.084 %/q AT Q2, before unemployment has moved (+0.008 pp) -- the literal loads the POLICY RATE itself (+0.00115*AU_I_GAP(-1)), so
% wage-setters price a forecast of unemployment off the rate. Prices error-correct to their own de-drifted path (row 11.14), not to unit labour
% cost, so nothing pulls them after wages: the real product wage falls -1.38 % at Q20 against GDP -0.55 % (N1.15's defect, register 1.-502), and
% a theory-consistent labour demand then HIRES into a tightening (N1.14b withdrawn). Under this form the same shock moves the real wage -0.18 %,
% GDP -0.54 % and the u-gap +0.23 pp are unchanged, and the CES real-wage leg keeps unemployment's sign.
% THE WAGE EQUATION AND EVERY COEFFICIENT IN IT ARE UNTOUCHED: au_w_kappa*(1-beta_w)/100 is the impact-preserving direct slack coefficient
% (N2.2g's derivation), DERIVED, not fitted. beta_w is READ from production's compiled model object, never typed.
% ⚠ DISCLOSED COST: the year-ended CPI response to 100 bp falls from about -0.22 pp to about -0.06 pp -- from ABOVE the class band
% (-0.157..-0.054) to its weak edge, and BELOW the RBA comparator (-0.10..-0.25). Comparators warn, they do not block (CLAUDE.md, 2026-08-18).
assert(nargin >= 2, 'apply_wage_slack: (modpath, root) both required');
if nargin < 3 || isempty(form), form = 'ecbmc'; end
assert(any(strcmp(form, {'ecbmc','pv'})), 'apply_wage_slack: form must be ''ecbmc'' or ''pv''');
assert(isfile(modpath), 'apply_wage_slack: %s does not exist', modpath);
if strcmp(form, 'pv'), fprintf('apply_wage_slack: form = pv -- the belief-VAR literal is left as aggregated (CONTROL)\n'); return, end
PJ = jsondecode(fileread(fullfile(root, '..', 'dd_twin', 'ported', 'model_object.json')));
beta_w = PJ.param(find(strcmp({PJ.param.name}, 'beta_w'), 1)).value;
assert(isscalar(beta_w) && beta_w > 0 && beta_w < 1, 'apply_wage_slack: production beta_w not read');
lines = regexp(fileread(modpath), '\n', 'split');
h = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_U\s*=.*;\s*$', 'once')));
assert(numel(h) == 1, 'apply_wage_slack: expected exactly ONE AU_PV_U equation in %s, found %d', modpath, numel(h));
assert(contains(lines{h}, 'AU_I_GAP(-1)') && contains(lines{h}, 'AU_U_GAP(-1)/100'), ...
       'apply_wage_slack: the AU_PV_U line is not the belief-VAR literal (already rewritten, or the block changed)');
lines{h} = sprintf('\tAU_PV_U =  (1-%.16g)*AU_U_GAP(-1)/100;', beta_w);   % build_joint_mce.m's own regexp still finds ONE AU_PV_U line
fid = fopen(modpath, 'w'); fwrite(fid, strjoin(lines, newline)); fclose(fid);
fprintf('apply_wage_slack ROW N1.15: %s -- AU_PV_U reads a CURRENT LAGGED u-gap; implied direct slack coefficient au_w_kappa*(1-beta_w)/100 with beta_w = %.4g\n', modpath, beta_w);
end
