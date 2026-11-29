% build_joint — aggregate the cherrypicked block estimates + identities into the
% AUSPAC's joint simulation model (auspac/model/consumption_joint.mod), then compile.
% Runs with CWD = auspac/model/. The generated .mod is TRACKED (it carries the
% estimates the parity record cites); its build dirs are gitignored.

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/

inputs_for_aggregate = {fullfile(root, 'simulation', 'estimation', 'consumption');
                        fullfile(root, 'simulation', 'estimation', 'policy');
                        fullfile(root, 'simulation', 'estimation', 'mining');
                        fullfile(root, 'simulation', 'estimation', 'business_inv');
                        fullfile(root, 'simulation', 'estimation', 'financial');
                        fullfile(root, 'simulation', 'estimation', 'dwelling');
                        fullfile(root, 'simulation', 'estimation', 'employment');
                        fullfile(root, 'simulation', 'estimation', 'prices');
                        fullfile(root, 'simulation', 'estimation', 'wages');
                        fullfile(root, 'simulation', 'estimation', 'exports');
                        fullfile(root, 'simulation', 'estimation', 'imports');
                        fullfile(root, 'simulation', 'estimation', 'fiscal');
                        fullfile(root, 'simulation', 'estimation', 'supply');
                        fullfile(root, 'simulation', 'identities')};

aggregate(fullfile(root, 'model', 'consumption_joint.mod'), {'stochastic,json=compute'}, ...
    fullfile(root, 'model'), inputs_for_aggregate{:});

% ROW N1.12: production's DEMAND leg in the employment target (the SHARED implementation -- build_joint_pf.m aggregates independently and calls it too).
nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'gapm'; end   % ⭐ REVIEW ROW 3.1 (register §1.-1169): DEFAULT 'gapm', R375's form on the MARKET sector's own gap. [superseded] 'gapt' (R375, register §1.-1070: the economy-wide output gap at t)
%   % [superseded, noted 2026-11-29 (register 1.-1222)] the line below is HISTORY: the real-wage leg is OFF in the compiled model (au_n_rw = 0, review row 3.2a, R434, register 1.-1168; re-tested and left off 2026-11-29, finding F08).
%   % ⭐ DEFAULT 'ygap_rw' AGAIN from ROW N1.15 (2026-09-22): the principal's CES real-wage leg, RE-ADOPTED once apply_wage_slack removed the real-wage cyclicality that withdrew it (R0, 100 bp: real wage -1.38 % -> -0.18 %; unemployment +0.23 pp WITH the leg). 'ygap' rebuilds N1.13's form. HISTORY:   % DEFAULT 'ygap' (N1.13). ⛔ ROW N1.14b's 'ygap_rw' (real-wage leg at -au_ces_sigma) was the default for ONE build and was WITHDRAWN (register 1.-502): in R0 it makes unemployment FALL after a monetary tightening, because AUSPAC's real product wage falls 1.0-1.5 % on a 100 bp shock. The switch stays; it cannot be the default until that cyclicality is fixed. 'demand' = N1.12 (control)
apply_live_n_target(fullfile(root, 'model', 'consumption_joint.mod'), root, nleg);
wsl = getenv('AUSPAC_WAGE_SLACK'); if isempty(wsl), wsl = 'ecbmc'; end   % ROW N1.15: ECB-MC's wage-slack form in the BASE (R0 and HY inherit it; MCE has had it since N2.2g); 'pv' = the control
apply_wage_slack(fullfile(root, 'model', 'consumption_joint.mod'), root, wsl);
apply_tg_income(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DH5.2 (R135, register 1.-674): the residents' real trading gain in the income anchor
apply_import_income_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);
apply_income_ratio_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW CT (R404)
%   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form
apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DW1 (register §1.-784): dwelling real rates on expected inflation, gap form
apply_review_rows(fullfile(root, 'model', 'consumption_joint.mod'), root);   % REVIEW ROWS 2.1, 1.4 (R434, register §1.-1168)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
fprintf('build_joint: consumption_joint compiled (%d endo, %d exo)\n', M_.endo_nbr, M_.exo_nbr);
