%% run_housing.m -- pac.estimate harness, housing investment block.
addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
diary results_housing_nls_log.txt
dynare nls_housing.mod

P = load('prep_housing.mat');
rho_use = min(P.rho_x, 0.99);
if rho_use ~= P.rho_x, fprintf('NOTE: target-growth rho clamped %.4f -> %.4f\n', P.rho_x, rho_use); end
set_param_value('rho_xh', rho_use);
set_param_value('cc_xh', P.c_x);
pac.initialize('pac_ih');

T = P.nQ;
DB = dseries([P.z, P.x, P.pvcal, P.dyg, P.spread, P.d20q1, P.d20q2, P.d20q3, P.d21q2, ones(T,1), nan(T,1)], ...
             dates(P.dates0), ...
             {'zih','xih','pvcal','dyg','spread','d20q1','d20q2','d20q3','d21q2','cst','e_zih'});
rng_est = dates(P.range_start):dates(P.range_end);
fprintf('Estimation range: %s .. %s\n', P.range_start, P.range_end);

g = P.hand_b;   % [int b0 b1 b2 b3spread d20q1 d20q2 d20q3 d21q2]
mkparams = @() struct('b0_ih',g(2),'b1_ih',g(3),'b2_ih',g(4),'b3_ih',g(5), ...
                      'g1_ih',g(6),'g2_ih',g(7),'g3_ih',g(8),'g4_ih',g(9),'c0_ih',g(1));

RES = struct(); RES.block = 'housing'; RES.eq = 'eq_pac_ih'; RES.pm = 'pac_ih';
RES.hand_b = P.hand_b; RES.hand_se = P.hand_se; RES.hand_names = {P.hand_names};
RES.hand_R2 = P.hand_R2; RES.hand_N = P.hand_N; RES.chi_hand = P.chi_hand;
RES.range = {P.range_start, P.range_end};

algos = {'csminwel', 'fminsearch', 'lsqnonlin'};
for ia = 1:numel(algos)
    fprintf('\n===== NLS (%s), housing =====\n', algos{ia});
    try
        pac.estimate.nls('eq_pac_ih', mkparams(), DB, rng_est, algos{ia});
        r = oo_.pac.pac_ih;
        RES.nls.(algos{ia}) = struct('parnames', {r.parnames}, 'est', r.estimator, ...
            'se', sqrt(diag(r.covariance)), 'tstat', r.student, 'R2', r.R2, 'ssr', r.ssr);
    catch me
        fprintf('NLS %s FAILED: %s\n', algos{ia}, me.message);
        RES.nls.(algos{ia}) = struct('error', me.message);
    end
    save('results_housing_nls.mat', '-struct', 'RES');
end

fprintf('\n===== Dynare iterative OLS, housing =====\n');
try
    pac.estimate.iterative_ols('eq_pac_ih', mkparams(), DB, rng_est);
    r = oo_.pac.pac_ih;
    RES.iols = struct('parnames', {r.parnames}, 'est', r.estimator, 'ssr', r.ssr);
    disp([r.parnames num2cell(r.estimator)]);
catch me
    fprintf('ITERATIVE OLS FAILED: %s\n', me.message);
    RES.iols = struct('error', me.message);
end
save('results_housing_nls.mat', '-struct', 'RES');
fprintf('housing block done.\n');
diary off
