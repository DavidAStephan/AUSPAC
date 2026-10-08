addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare nls_employment.mod
P = load('prep_employment.mat');
set_param_value('rho_xn', min(P.rho_x,0.99)); set_param_value('cc_xn', P.c_x);
pac.initialize('pac_n');
T = P.nQ;
DB = dseries([P.z, P.x, P.pvgap, P.dq, P.d20q2, P.d20q3, ones(T,1), nan(T,1)], dates(P.dates0), ...
             {'zn','xn','pvgap','dq','d20q2','d20q3','cst','e_zn'});
rng_est = dates(P.range_start):dates(P.range_end);
g = P.hand_b;
eparams = struct('b0_n',g(2),'b1_n',g(3),'b2_n',g(4),'b3_n',g(5),'b4_n',g(6),'g2_n',g(7),'g3_n',g(8),'c0_n',g(1));
pac.estimate.nls('eq_pac_n', eparams, DB, rng_est, 'csminwel');   % regenerates r_eq_pac_n
rehash path
DB2 = feval([M_.fname '.dynamic_set_auxiliary_series'], DB, M_.params);
DATA = DB2([rng_est(1)-1, rng_est]).data;
R = load('results_employment_nls.mat');
declnames = {'b0_n','b1_n','b2_n','b3_n','b4_n','g2_n','g3_n','c0_n'};
pv_nls = zeros(8,1); pv_iols = zeros(8,1); pv_hand = [g(2);g(3);g(4);g(5);g(6);g(7);g(8);g(1)];
for i=1:8
    pv_nls(i)  = R.nls.csminwel.est(strcmp(R.nls.csminwel.parnames, declnames{i}));
    pv_iols(i) = R.iols.est(strcmp(R.iols.parnames, declnames{i}));
end
rfun = @(p) feval('nls_employment.r_eq_pac_n', p, DATA, M_, oo_);
r1 = rfun(pv_nls); r2 = rfun(pv_iols); r3 = rfun(pv_hand);
fprintf('true-eq SSR at NLS params  : %.4f\n', r1'*r1);
fprintf('true-eq SSR at IOLS params : %.4f\n', r2'*r2);
fprintf('true-eq SSR at HAND params : %.4f\n', r3'*r3);
