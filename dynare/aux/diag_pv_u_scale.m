% diag_pv_u_scale.m -- companion-implied lambda = slope(pv_u_gap on u_gap); kappa_w = 34.32/lambda.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog
[A0,~,AR,~] = get_companion_matrix('esat_consumption','var');
names = cellfun(@(x) strtrim(char(x)), M_.var.esat_consumption.list_of_variables_in_companion_var, 'UniformOutput', false);
k = numel(names); if ndims(AR)==3, AR1=AR(:,:,1); else, AR1=AR; end
if isempty(A0), A0=eye(k); end
Phi = A0(1:k,1:k)\AR1(1:k,1:k);
beta_w = 0.98; wt = 0.02;
iu = find(strcmp(names,'u_gap'));
eu = zeros(1,k); eu(iu) = 1;
h = wt * eu * ((eye(k) - beta_w*Phi) \ Phi);
% direct companion simulation with LIVE-model shock stds on own-state rows
sd = containers.Map({'yhat_nm','q_m_gap','yhat_dw_gap','yhat_us','i_gap','pi_au_gap'}, ...
                    [0.005356, 0.01797, 0.00239, 0.011118, 0.1105, 0.4867]);
T = 30000; x = zeros(k,1); U = zeros(T,1); PV = zeros(T,1);
rng(7);
for t = 1:T
    e = zeros(k,1);
    for nm = keys(sd), j = find(strcmp(names, nm{1})); if ~isempty(j), e(j) = sd(nm{1})*randn; end, end
    PV(t) = h * x;              % pv_t uses x_{t-1}
    x = Phi*x + e;
    U(t) = x(iu);
end
U2 = U(200:end-1); PV2 = PV(201:end);   % align pv_t with u_{t-1}? use contemporaneous pairing pv_t vs u_t:
Uc = U(200:end); PVc = [PV(201:end); h*x];
b = [ones(size(Uc)) Uc] \ PVc;
fprintf('SCALE lambda=%.4f corr=%.3f -> kappa_w = 34.32/lambda = %.1f\n', b(2), corr(Uc,PVc), 34.32/b(2));
