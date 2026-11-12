% build_joint_pf — the PERFECT-FORESIGHT variant of AUSPAC's joint simulation model
% (register §1.-80). Runs with CWD = auspac/model/.
%
% IT IS THE SAME MODEL. Identical cherrypicked inputs, identical equations, identical
% parameters — the ONLY difference is the preprocessor option line that `aggregate`
% writes at the top of the generated .mod:
%     backward : // --+ options: stochastic,json=compute +--
%     PF       : // --+ options: json=compute +--
%
% ⚠⚠⚠ THAT ONE DIRECTIVE IS THE WHOLE REASON THIS FILE EXISTS, AND PRODUCTION ALREADY
% PAID FOR THE LESSON. §1.-66 recorded it as "unknown-#1 blocker": production's PFMODE
% could not be made to work until the line-1 `options: stochastic` directive was
% REMOVED, and the suspicion that perfect foresight was incompatible with trending
% variables turned out to be false — "PF + trend-vars is FINE". AUSPAC's joint model
% has carried `stochastic` on line 1 since §1.-70 because `build_joint.m` asks for it,
% so a PF solve of `consumption_joint.mod` would have hit exactly the same wall.
%
% The two .mod files are kept SIDE BY SIDE rather than one being switched, because the
% backward model is AUSPAC's production object — every gate and every parity exercise
% runs against it — and a build that silently changed its solve mode would be the
% §1.-56 failure mode. Both are TRACKED, and their equation blocks must be identical;
% probes/pf_phase0_probe.m asserts that byte-for-byte.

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

aggregate(fullfile(root, 'model', 'consumption_joint_pf.mod'), {'json=compute'}, ...
    fullfile(root, 'model'), inputs_for_aggregate{:});
% ROW N1.12: the SAME shared rewrite as build_joint.m -- two aggregate() sites that must agree are a drift hazard (row 12.7's L97A finding).
nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'gapm'; end   % ⭐ REVIEW ROW 3.1 (register §1.-1169): DEFAULT 'gapm', R375's form on the MARKET sector's own gap. [superseded] 'gapt' (R375, register §1.-1070: the economy-wide output gap at t)
%   % ⭐ DEFAULT 'ygap_rw' AGAIN from ROW N1.15 (2026-09-22): the principal's CES real-wage leg, RE-ADOPTED once apply_wage_slack removed the real-wage cyclicality that withdrew it (R0, 100 bp: real wage -1.38 % -> -0.18 %; unemployment +0.23 pp WITH the leg). 'ygap' rebuilds N1.13's form. HISTORY:   % DEFAULT 'ygap' (N1.13). ⛔ ROW N1.14b's 'ygap_rw' (real-wage leg at -au_ces_sigma) was the default for ONE build and was WITHDRAWN (register 1.-502): in R0 it makes unemployment FALL after a monetary tightening, because AUSPAC's real product wage falls 1.0-1.5 % on a 100 bp shock. The switch stays; it cannot be the default until that cyclicality is fixed. 'demand' = N1.12 (control)
apply_live_n_target(fullfile(root, 'model', 'consumption_joint_pf.mod'), root, nleg);
wsl = getenv('AUSPAC_WAGE_SLACK'); if isempty(wsl), wsl = 'ecbmc'; end   % ROW N1.15: ECB-MC's wage-slack form in the BASE (R0 and HY inherit it; MCE has had it since N2.2g); 'pv' = the control
apply_wage_slack(fullfile(root, 'model', 'consumption_joint_pf.mod'), root, wsl);
apply_tg_income(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DH5.2 (R135, register 1.-674)
apply_import_income_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);
apply_income_ratio_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW CT (R404)
%   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form
apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DW1 (register §1.-784)
apply_review_rows(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % REVIEW ROWS 2.1, 1.4 (R434, register §1.-1168)

fprintf('build_joint_pf: consumption_joint_pf.mod written (PF variant, no `stochastic`)\n');
