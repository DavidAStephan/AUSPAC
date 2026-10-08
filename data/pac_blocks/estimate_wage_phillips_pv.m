%% estimate_wage_phillips_pv.m — FR-BDF-style wage-Phillips: regress on the
% PRESENT VALUE of the unemployment gap (the expected discounted sum), not the
% contemporaneous u_gap. Tests whether kappa_w estimated on pv_u_gap matches the
% production value (0.343, which estimate_wage_phillips.m fit on contemporaneous
% u_hat as an acknowledged "static proxy for pv_u_gap").
%
% FR-BDF wp736 line 2611-2615: the wage-Phillips slope is "an elasticity of wage
% inflation w.r.t. the expected discounted sum of future unemployment gaps."
% pv_u_gap_t = (1-beta_w) * sum_j beta_w^j E_t[u_{t+j}], E_t from a small VAR/AR.
% Model uses beta_w = 0.98 and weight (1-beta_w) (au_pac.mod build_pv_var pv_u_gap row).
clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir,'data','pac_helpers'));
beta_w = 0.98;

E = load(fullfile(projectdir,'archive','estimation_data.mat'));
M = load(fullfile(projectdir,'archive','estimation_meta.mat'));
S = load(fullfile(projectdir,'archive','supply_data.mat'));
L = load(fullfile(projectdir,'data','l2_data_layer_v2.mat'));
l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)

T = numel(E.pi_w);
qkey = @(d) year(d)*10 + ceil(month(d)/3);
est_start = M.meta.sample_start;
est_dates = est_start + calquarters(0:T-1);
ek = qkey(est_dates);
lk = qkey(L.dates);

pi_w = E.pi_w(:);
pibar = NaN(T,1); u_hat = NaN(T,1); ygap = NaN(T,1);
for t=1:T
    ix = find(lk==ek(t),1);
    if ~isempty(ix), pibar(t)=L.pi_au_trend(ix); u_hat(t)=L.u_hat(ix); end
end
pi_c = E.pi_au(:) + pibar;
ygap_full = E.yhat_au(:);   % output gap aligned to estimation sample

% productivity growth (same as estimate_wage_phillips.m; _lvl fields are LOG levels)
prod_lvl = S.q_total_lvl - S.n_total_lvl;
if isfield(S,'dates'), sk=qkey(S.dates); else, sk=qkey(datetime(1990,1,1)+calquarters(0:numel(prod_lvl)-1)); end
dln_prod_arr=[NaN;diff(prod_lvl)*100]; dln_prod=NaN(T,1);   % (pre-2026-07-24 bug: diff(log(logQ/logN)))
for t=1:T, ix=find(sk==ek(t),1); if ~isempty(ix), dln_prod(t)=dln_prod_arr(ix); end; end

lag1=@(x)[NaN;x(1:end-1)];

%% ---- build pv_u_gap three ways from u_hat (on the estimation-sample series) ----
uu = u_hat;                      % unemployment gap, estimation-sample aligned
% AR(1)
ul=lag1(uu); v=~isnan(uu)&~isnan(ul); rho1 = ul(v)\uu(v);    % no const (gap)
g1 = (1-beta_w)/(1-beta_w*rho1);
pv_ar1 = g1*uu;

% AR(2): companion A=[a1 a2; 1 0]; pv = (1-b)*e1'*(I-bA)^{-1}*z_t, z=[u_t;u_{t-1}]
X2=[lag1(uu) lag1(lag1(uu))]; v2=~any(isnan([X2 uu]),2);
a = X2(v2,:)\uu(v2); A=[a(1) a(2);1 0]; e1=[1;0];
W2=(1-beta_w)*(e1.'/(eye(2)-beta_w*A));
pv_ar2=NaN(T,1);
for t=2:T, if ~isnan(uu(t))&&~isnan(uu(t-1)), pv_ar2(t)=W2*[uu(t);uu(t-1)]; end; end

% Bivariate Okun VAR(1) {u, ygap}: pv of u from the joint forecast
Z=[uu ygap_full]; Zl=[lag1(uu) lag1(ygap_full)]; vv=~any(isnan([Z Zl]),2);
B = Zl(vv,:)\Z(vv,:);            % rows: next = B'*current ; B is 2x2 (each col a var eq)
Avar = B.';                      % so Z_t = Avar*Z_{t-1}
eu=[1;0];
Wv=(1-beta_w)*(eu.'/(eye(2)-beta_w*Avar));
pv_var=NaN(T,1);
for t=1:T, if ~any(isnan([uu(t) ygap_full(t)])), pv_var(t)=Wv*[uu(t);ygap_full(t)]; end; end

fprintf('\nu_hat AR(1) persistence rho = %.3f  -> AR(1) PV scale g=(1-bw)/(1-bw*rho)=%.3f\n', rho1, g1);
fprintf('AR(2) coefs a1=%.3f a2=%.3f ; VAR(1) u-eq own=%.3f ygap=%.3f\n', a(1),a(2),Avar(1,1),Avar(1,2));
fprintf('mean |pv/u| : AR1=%.3f AR2=%.3f VAR=%.3f  (PV vs contemporaneous gap scale)\n', ...
    g1, mean(abs(pv_ar2./uu),'omitnan'), mean(abs(pv_var./uu),'omitnan'));

%% ---- run the SAME wage-Phillips OLS with each slack regressor ----
names={'(intercept)','pi_w(-1)','pi_c','pibar_au','SLACK','dln_prod'};
runols=@(slack) ols_with_se([ones(T,1) lag1(pi_w) pi_c pibar slack dln_prod], pi_w);
report=@(tag,b,se,ts,R2,N) fprintf('%-26s kappa_w = %+7.4f (se %.4f, t %5.2f)   [lam_w %.3f gam_w %.3f R2 %.3f N %d]\n',...
    tag, -b(5), se(5), ts(5), b(2), b(3), R2, N);

fprintf('\n================ WAGE-PHILLIPS SLOPE: contemporaneous vs PV ================\n');
cases={'u_hat (production proxy)',u_hat; 'pv_u_gap AR(1)',pv_ar1; 'pv_u_gap AR(2)',pv_ar2; 'pv_u_gap VAR{u,ygap}',pv_var};
for c=1:size(cases,1)
    sl=cases{c,2}; X=[ones(T,1) lag1(pi_w) pi_c pibar sl dln_prod];
    vfin=~any(isnan([X pi_w]),2);
    [b,se,ts,R2,~,N]=ols_with_se(X(vfin,:),pi_w(vfin));
    report(cases{c,1},b,se,ts,R2,N);
end
fprintf('\nProduction applies kappa_w=0.3432 (the u_hat slope) to pv_u_gap in the model.\n');
fprintf('FR-BDF-consistent value = the pv_u_gap row above. Ratio = inconsistency factor.\n');
