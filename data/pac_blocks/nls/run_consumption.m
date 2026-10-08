%% run_consumption.m -- pac.estimate harness, consumption block.
% Run AFTER prep_data.m. NLS (csminwel, fminsearch, lsqnonlin) first, Dynare
% iterative OLS last (it has no iteration cap and may cycle; results are
% saved incrementally so a hang cannot destroy the NLS output).
addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
diary results_consumption_nls_log.txt
dynare nls_consumption.mod

P = load('prep_consumption.mat');
rho_use = min(P.rho_x, 0.99);
if rho_use ~= P.rho_x, fprintf('NOTE: target-growth rho clamped %.4f -> %.4f\n', P.rho_x, rho_use); end
set_param_value('rho_xc', rho_use);
set_param_value('cc_xc', P.c_x);
pac.initialize('pac_c');

T = P.nQ;
DB = dseries([P.z, P.x, P.pv2yh, P.pvrlh, P.dybar, P.htm, P.imp, ...
              P.d20q1, P.d20q2, P.d20q3, P.d20q4, ones(T,1), nan(T,1)], ...
             dates(P.dates0), ...
             {'zc','xc','pv2yh','pvrlh','dybar','htm','imp','d20q1','d20q2','d20q3','d20q4','cst','e_zc'});
rng_est = dates(P.range_start):dates(P.range_end);
fprintf('Estimation range: %s .. %s\n', P.range_start, P.range_end);

g = P.hand_b;   % [int b0 b1 a1 bPAC b2 b3 d20q1 d20q2 d20q3 d20q4]
mkparams = @() struct('b0_c',g(2),'b1_c',g(3),'a1_c',g(4),'bpac_c',g(5),'b2_c',g(6),'b3_c',g(7), ...
                      'g1_c',g(8),'g2_c',g(9),'g3_c',g(10),'g4_c',g(11),'c0_c',g(1));

RES = struct(); RES.block = 'consumption'; RES.eq = 'eq_pac_c'; RES.pm = 'pac_c';
RES.hand_b = P.hand_b; RES.hand_se = P.hand_se; RES.hand_names = {P.hand_names};
RES.hand_R2 = P.hand_R2; RES.hand_N = P.hand_N; RES.chi_hand = P.chi_hand;
RES.range = {P.range_start, P.range_end};

algos = {'csminwel', 'fminsearch', 'lsqnonlin'};
for ia = 1:numel(algos)
    fprintf('\n===== NLS (%s), consumption =====\n', algos{ia});
    try
        pac.estimate.nls('eq_pac_c', mkparams(), DB, rng_est, algos{ia});
        r = oo_.pac.pac_c;
        RES.nls.(algos{ia}) = struct('parnames', {r.parnames}, 'est', r.estimator, ...
            'se', sqrt(diag(r.covariance)), 'tstat', r.student, 'R2', r.R2, 'ssr', r.ssr);
    catch me
        fprintf('NLS %s FAILED: %s\n', algos{ia}, me.message);
        RES.nls.(algos{ia}) = struct('error', me.message);
    end
    save('results_consumption_nls.mat', '-struct', 'RES');
end

fprintf('\n===== Dynare iterative OLS, consumption =====\n');
try
    pac.estimate.iterative_ols('eq_pac_c', mkparams(), DB, rng_est);
    r = oo_.pac.pac_c;
    RES.iols = struct('parnames', {r.parnames}, 'est', r.estimator, 'ssr', r.ssr);
    disp([r.parnames num2cell(r.estimator)]);
catch me
    fprintf('ITERATIVE OLS FAILED: %s\n', me.message);
    RES.iols = struct('error', me.message);
end
save('results_consumption_nls.mat', '-struct', 'RES');
fprintf('consumption block done.\n');
diary off
