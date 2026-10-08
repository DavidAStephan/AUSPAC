addpath(fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare nls_housing.mod
P = load('prep_housing.mat');
set_param_value('rho_xh', min(P.rho_x,0.99)); set_param_value('cc_xh', P.c_x);
pac.initialize('pac_ih');
T = P.nQ;
DB = dseries([P.z, P.x, P.pvcal, P.dyg, P.spread, P.d20q1, P.d20q2, P.d20q3, P.d21q2, ones(T,1), nan(T,1)], ...
             dates(P.dates0), {'zih','xih','pvcal','dyg','spread','d20q1','d20q2','d20q3','d21q2','cst','e_zih'});
rng_est = dates(P.range_start):dates(P.range_end);
g = P.hand_b;
eparams = struct('b0_ih',g(2),'b1_ih',g(3),'b2_ih',g(4),'b3_ih',g(5),'g1_ih',g(6),'g2_ih',g(7),'g3_ih',g(8),'g4_ih',g(9),'c0_ih',g(1));
pac.estimate.nls('eq_pac_ih', eparams, DB, rng_est, 'csminwel');
rehash path
DB2 = feval([M_.fname '.dynamic_set_auxiliary_series'], DB, M_.params);
DATA = DB2([rng_est(1)-1, rng_est]).data;
R = load('results_housing_nls.mat');
declnames = {'b0_ih','b1_ih','b2_ih','b3_ih','g1_ih','g2_ih','g3_ih','g4_ih','c0_ih'};
n = numel(declnames); pv_nls=zeros(n,1); pv_iols=zeros(n,1);
for i=1:n
    pv_nls(i)  = R.nls.csminwel.est(strcmp(R.nls.csminwel.parnames, declnames{i}));
    pv_iols(i) = R.iols.est(strcmp(R.iols.parnames, declnames{i}));
end
pv_hand = [g(2);g(3);g(4);g(5);g(6);g(7);g(8);g(9);g(1)];
rfun = @(p) feval('nls_housing.r_eq_pac_ih', p, DATA, M_, oo_);
r1=rfun(pv_nls); r2=rfun(pv_iols); r3=rfun(pv_hand);
fprintf('HOUS true-eq SSR: NLS %.4f (reported %.4f) | IOLS %.4f | HAND %.4f\n', r1'*r1, R.nls.csminwel.ssr, r2'*r2, r3'*r3);
