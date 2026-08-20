% run_probe1b.m — Probe 1b: TWO PAC blocks (consumption + investment), each with its
% own trend_component_model sharing the common trend U2_H_Q_YER400, estimated in
% separate .mod files, cherrypicked into separate folders, aggregate()d with the
% identities, then jointly simulated with inverted residuals.
% Judge by report tokens, never exit codes (§1.-66 teardown-segfault trap).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');

try
    fprintf('=== PROBE1B step 1: consumption block estimation ===\n');
    consumption;
    fprintf('PROBE1B_BLOCK_C: PASS\n');
catch ME
    fprintf('PROBE1B_BLOCK_C: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
    exit(1);
end

try
    fprintf('=== PROBE1B step 2: investment block estimation ===\n');
    investment;
    fprintf('PROBE1B_BLOCK_I: PASS\n');
catch ME
    fprintf('PROBE1B_BLOCK_I: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
    exit(1);
end

try
    fprintf('=== PROBE1B step 3: aggregate + joint simulation ===\n');
    dbase = dseries('model_data_updated2.mat');
    dbase = dbase(dates('2008Q1'):dates('2018Q4'));
    dbase{'res_U2_HH_COR'} = [];
    dbase{'res_U2_ITR'}    = [];

    ROOT_FOLDER = cd;
    inputs_for_aggregate = {[cd,'/simulation/estimation_c'];
                            [cd,'/simulation/estimation_i'];
                            [cd,'/simulation/identities']};
    aggregate(sprintf('%s/examples/joint2.mod',ROOT_FOLDER), {'stochastic,json=compute'}, cd, inputs_for_aggregate{:});

    cd(sprintf('%s/examples/', ROOT_FOLDER))
    dynare('joint2', 'stochastic', 'nopreprocessoroutput', 'notime')

    options.solve_algo = 14; options.maxiter = 500; options.tolx = 1e-6; options.tolf = 1e-6;

    % Evaluate both PAC expectation series, invert residuals, joint backward simulation.
    dbase = equation.evaluate(dbase, {'pac_expectation_pac_consumption', 'pac_expectation_pac_investment'});
    [dbase, info] = checkdatabaseforinversion(dbase(dates('2009Q1'):dates('2018Q4')), M_);
    [residuals, info] = calibrateresiduals(dbase(dates('2009Q3'):dates('2018Q4')), info, M_);

    start_date = dates('2013Q1');
    end_date   = dates('2015Q4');
    dbase_full = merge(dbase, residuals);
    innovations = dbase_full{M_.exo_names{:}};
    all_vars  = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
    dbase_mod = dbase{all_vars{:}};

    innovations.res_U2_HH_COR = innovations.res_U2_HH_COR*0;
    innovations.res_U2_ITR    = innovations.res_U2_ITR*0;
    simulation = simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), length(start_date:end_date), innovations(start_date:end_date));

    % ygrowth on the FULL series, window after (windowing first strips the lags).
    cgs = ygrowth(simulation.U2_HH_COR); cg = cgs(start_date:end_date).data*100;
    igs = ygrowth(simulation.U2_ITR);    ig = igs(start_date:end_date).data*100;
    ygs = ygrowth(simulation.U2_YER);    yg = ygs(start_date:end_date).data*100;
    assert(all(isfinite(cg)) && all(isfinite(ig)) && all(isfinite(yg)), 'non-finite joint simulation');
    fprintf('joint sim y-o-y ranges: C [%.2f, %.2f]  I [%.2f, %.2f]  Y [%.2f, %.2f]\n', ...
        min(cg), max(cg), min(ig), max(ig), min(yg), max(yg));
    fprintf('PROBE1B_JOINT_SIM: PASS\n');
    fprintf('PROBE1B: ALL LEGS PASS\n');
catch ME
    fprintf('PROBE1B_JOINT_SIM: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
