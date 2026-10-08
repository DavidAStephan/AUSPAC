addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare nls_consumption.mod
P = load('prep_consumption.mat');
set_param_value('rho_xc', min(P.rho_x,0.99)); set_param_value('cc_xc', P.c_x);
pac.initialize('pac_c');
T = P.nQ;
DB = dseries([P.z, P.x, P.pv2yh, P.pvrlh, P.dybar, P.htm, P.imp, P.d20q1, P.d20q2, P.d20q3, P.d20q4, ones(T,1), nan(T,1)], ...
             dates(P.dates0), {'zc','xc','pv2yh','pvrlh','dybar','htm','imp','d20q1','d20q2','d20q3','d20q4','cst','e_zc'});
rng_est = dates(P.range_start):dates(P.range_end);
g = P.hand_b;
eparams = struct('b0_c',g(2),'b1_c',g(3),'a1_c',g(4),'bpac_c',g(5),'b2_c',g(6),'b3_c',g(7),'g1_c',g(8),'g2_c',g(9),'g3_c',g(10),'g4_c',g(11),'c0_c',g(1));
pac.estimate.nls('eq_pac_c', eparams, DB, rng_est, 'csminwel');
rehash path
DB2 = feval([M_.fname '.dynamic_set_auxiliary_series'], DB, M_.params);
DATA = DB2([rng_est(1)-1, rng_est]).data;
R = load('results_consumption_nls.mat');
declnames = {'b0_c','b1_c','a1_c','bpac_c','b2_c','b3_c','g1_c','g2_c','g3_c','g4_c','c0_c'};
n = numel(declnames); pv_nls=zeros(n,1); pv_iols=zeros(n,1);
for i=1:n
    pv_nls(i)  = R.nls.csminwel.est(strcmp(R.nls.csminwel.parnames, declnames{i}));
    pv_iols(i) = R.iols.est(strcmp(R.iols.parnames, declnames{i}));
end
pv_hand = [g(2);g(3);g(4);g(5);g(6);g(7);g(8);g(9);g(10);g(11);g(1)];
rfun = @(p) feval('nls_consumption.r_eq_pac_c', p, DATA, M_, oo_);
r1=rfun(pv_nls); r2=rfun(pv_iols); r3=rfun(pv_hand);
fprintf('CONS true-eq SSR: NLS %.4f (reported %.4f) | IOLS %.4f | HAND %.4f\n', r1'*r1, R.nls.csminwel.ssr, r2'*r2, r3'*r3);
