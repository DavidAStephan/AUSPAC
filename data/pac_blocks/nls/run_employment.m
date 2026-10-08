%% run_employment.m -- pac.estimate harness, employment block (depth 3).
addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
diary results_employment_nls_log.txt
dynare nls_employment.mod

P = load('prep_employment.mat');
rho_use = min(P.rho_x, 0.99);
if rho_use ~= P.rho_x, fprintf('NOTE: target-growth rho clamped %.4f -> %.4f\n', P.rho_x, rho_use); end
set_param_value('rho_xn', rho_use);
set_param_value('cc_xn', P.c_x);
pac.initialize('pac_n');

T = P.nQ;
DB = dseries([P.z, P.x, P.pvgap, P.dq, P.d20q2, P.d20q3, ones(T,1), nan(T,1)], ...
             dates(P.dates0), ...
             {'zn','xn','pvgap','dq','d20q2','d20q3','cst','e_zn'});
rng_est = dates(P.range_start):dates(P.range_end);
fprintf('Estimation range: %s .. %s\n', P.range_start, P.range_end);

g = P.hand_b;   % [int b0 b1 b2 b3 b4 d20q2 d20q3]
mkparams = @() struct('b0_n',g(2),'b1_n',g(3),'b2_n',g(4),'b3_n',g(5),'b4_n',g(6), ...
                      'g2_n',g(7),'g3_n',g(8),'c0_n',g(1));

RES = struct(); RES.block = 'employment'; RES.eq = 'eq_pac_n'; RES.pm = 'pac_n';
RES.hand_b = P.hand_b; RES.hand_se = P.hand_se; RES.hand_names = {P.hand_names};
RES.hand_R2 = P.hand_R2; RES.hand_N = P.hand_N; RES.chi_hand = P.chi_hand;
RES.range = {P.range_start, P.range_end};

algos = {'csminwel', 'fminsearch', 'lsqnonlin'};
for ia = 1:numel(algos)
    fprintf('\n===== NLS (%s), employment =====\n', algos{ia});
    try
        pac.estimate.nls('eq_pac_n', mkparams(), DB, rng_est, algos{ia});
        r = oo_.pac.pac_n;
        RES.nls.(algos{ia}) = struct('parnames', {r.parnames}, 'est', r.estimator, ...
            'se', sqrt(diag(r.covariance)), 'tstat', r.student, 'R2', r.R2, 'ssr', r.ssr);
    catch me
        fprintf('NLS %s FAILED: %s\n', algos{ia}, me.message);
        RES.nls.(algos{ia}) = struct('error', me.message);
    end
    save('results_employment_nls.mat', '-struct', 'RES');
end

fprintf('\n===== Dynare iterative OLS, employment =====\n');
try
    pac.estimate.iterative_ols('eq_pac_n', mkparams(), DB, rng_est);
    r = oo_.pac.pac_n;
    RES.iols = struct('parnames', {r.parnames}, 'est', r.estimator, 'ssr', r.ssr);
    disp([r.parnames num2cell(r.estimator)]);
catch me
    fprintf('ITERATIVE OLS FAILED: %s\n', me.message);
    RES.iols = struct('error', me.message);
end
save('results_employment_nls.mat', '-struct', 'RES');
fprintf('employment block done.\n');
diary off
