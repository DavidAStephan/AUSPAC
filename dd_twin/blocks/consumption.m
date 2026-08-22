% dd-twin consumption block estimation (composite-target pilot, register §1.-70
% Step 1 part 2). Runs with CWD = dd_twin/blocks/ (the twin's estimation CWD —
% dynare writes its build dirs here, both gitignored). Reads ../data/dbase.mat;
% cherrypicks the estimated equations to ../simulation/estimation/consumption/;
% saves ../data/dbase_updated.mat.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic and twin estimates must
% be reproducible.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase.mat'));
% The O-target block is written in LOGS (the composite-target API forbids unary
% ops in the target equation — see consumption.mod), so the dummy the target
% equation is estimated on carries log(AU_HH_COR), not the level.
dbase.AU_HH_COR_tmp = log(dbase.AU_HH_COR);

% State port: production constants READ from model_object.json (never typed).
PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
port = struct();
port.a_c_pi     = pprod('a_c_pi') / 100;
port.a_c_yh     = pprod('a_c_yh');
port.rho_yh_aux = pprod('rho_yh_aux');
port.a_yh_y     = pprod('a_yh_y');
port.a_yh_u     = pprod('a_yh_u');
port.w_qn_c_sum = pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw');
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data;
yh   = nan(size(ygap)); okg = find(isfinite(ygap) & isfinite(ugap)); yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = port.rho_yh_aux*yh(t-1) + port.a_yh_y*port.w_qn_c_sum*ygap(t-1) + port.a_yh_u*(ugap(t-1)/100);
end
dbase.AU_YH_RATIO     = dseries(yh, dbase.dates(1), 'AU_YH_RATIO');
dbase.res_AU_YH_RATIO = dseries(zeros(size(yh)), dbase.dates(1), 'res_AU_YH_RATIO');
rangeOLS    = dates('1995Q1'):dates('2026Q1');
rangeExtVar = dates('1995Q1'):dates('2026Q1');
lastgap     = dbase.dates(okg(end));
rangeVarNew = dates('1995Q1'):lastgap;
rangePAC    = dates('1996Q2'):lastgap;

if isfolder(sprintf('%s/+consumption', pwd())), rmdir('+consumption', 's'); end
if isfolder(sprintf('%s/consumption', pwd())), rmdir('consumption', 's'); end

dynare('consumption', 'nopreprocessoroutput', 'notime')
for fn = fieldnames(port)', set_param_value(fn{1}, port.(fn{1})); end

% Target: constant estimated, income elasticity imposed at 1 (in the .mod). The
% fitted value IS the log O-target, so no exp() transform (part 1 needed one
% because its LHS was log(AU_HH_COR_tmp) feeding a level variable).
dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR_L'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);

% The two companion (agents' perceived law) equations by SUR: the trend's drift
% and the rate gap's persistence. Both are SPEEDS, so they are estimated, not
% imposed; au_i_gap_ar_L1 is reported beside production's belief a1_i = 0.93 in
% the block report — a comparator, not a wall.
sur(dbase, {'au_hh_ocor_drift', 'au_hh_ocor_ar_L1', 'au_i_gap_ar_L1'}, ...
    {'AU_HH_OCOR_L', 'AU_I_GAP'}, 'AU_HH_OCOR_L', true, rangeExtVar);
sur(dbase, {'au_c_pigap_ar_L1', 'au_c_ygap_ar_L1', 'au_c_ugap_ar_L1'}, ...
    {'AU_PI_GAP', 'AU_Y_GAP', 'AU_U_GAP'}, 'AU_PI_GAP', true, rangeVarNew);
betaC = pval('au_beta_discount_consumption');
Fpv = [port.rho_yh_aux, port.a_yh_y*port.w_qn_c_sum, port.a_yh_u/100; 0, pval('au_c_ygap_ar_L1'), 0; 0, 0, pval('au_c_ugap_ar_L1')];
wpv = (1 - betaC) * ([1 0 0] / (eye(3) - betaC*Fpv));
set_param_value('a_c_pv_yh', port.a_c_yh*wpv(1)); set_param_value('a_c_pv_ygap', port.a_c_yh*wpv(2)); set_param_value('a_c_pv_ugap', port.a_c_yh*wpv(3));

% PAC host by NLS on the COMPOSITE target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_HH_TARGET'});
dbase.res_AU_HH_COR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_HH_COR');
pac.initialize('pac_consumption');
pac.update.expectation('pac_consumption');
pac.estimate.nls('AU_CONSUMPTION_PAC', eparams_c, dbase, rangePAC, 'annealing');

% pac.print CRASHES on a composite target in this Dynare vintage —
% print_expectations.m:442 indexes transformations{k,2} on a 1-column cell.
% Not a blocker: the three .inc artefacts it exists to write are already on disk
% by then (they are written before the crash), and the block report below carries
% the same numbers. Recorded as an API finding, not worked around silently.
try
    pac.print('pac_consumption', 'AU_CONSUMPTION_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

% Block report: what the composite target minted here, so the estimable pilot's
% own numbers are on the record beside the design2 article's.
fid = fopen('consumption_block_report.txt', 'w');
fprintf(fid, 'dd-twin consumption block — ESTIMABLE composite-target pilot\n');
fprintf(fid, 'companion: esat_consumption (var_model, 6 members — §1.-90 state port re-applied by apply_port.py)\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_consumption_tar_const','au_hh_ocor_drift','au_hh_ocor_ar_L1','au_i_gap_ar_L1', ...
          'au_ecm_pac_consumption','au_hh_cor_pac_L1'}
    fprintf(fid, '  %-28s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (coefficient policy: targets imposed, disclosed):\n');
for nm = {'au_hh_dir','a_c_i','au_beta_discount_consumption'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nported (READ) + PV-anchor weights (derived):\n');
for nm = {'a_c_pi','a_c_yh','rho_yh_aux','a_yh_y','a_yh_u','w_qn_c_sum','a_c_pv_yh','a_c_pv_ygap','a_c_pv_ugap'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ncomparators (production values; WARNINGS, never walls):\n');
fprintf(fid, '  au_i_gap_ar_L1 vs belief a1_i     : %+.4f vs +0.9300\n', pval('au_i_gap_ar_L1'));
fprintf(fid, '  au_ecm_pac_consumption vs b0_c    : %+.4f vs +0.2006  (different objects:\n', pval('au_ecm_pac_consumption'));
fprintf(fid, '    EC onto a trending O-target vs onto the stationary c_hat gap — §7 of the scoping doc)\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_consumption_') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-56s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nunrolled PAC expectation (the SHAPE is the thing to read — it must load\n');
fprintf(fid, 'GROWTH states, not log levels):\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-expression.inc')));
fprintf(fid, 'growth-neutrality term:\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-growth-neutrality-correction.inc')));
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\nCONSUMPTION BLOCK: ESTIMATED\n');
fclose(fid);

% Cherry-pick the estimated equations for the aggregate simulation model.
% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_TARGET', 'AU_YH_RATIO'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: estimated, cherrypicked, dbase_updated saved\n');
type('consumption_block_report.txt');
