% derive_supply_pins.m -- re-derive the supply-side multiplier pins under promoted
% rho_pop=0.5579 (fix-fleet 2026-07-24), using the check_bk_var linearised T/R machinery.
%   Exp 1: +1% permanent population level -- one-off eps_pop_bar = 0.01*(1-rho_pop)
%          (dln_pop_bar AR(1) cumulates to eps/(1-rho) in the level).
%   Exp 2: +1% permanent trend hours -- rho_hstar overridden to 1 (permanent step),
%          one-off eps_hstar = 0.01. (Same convention as the deleted probe_pop.m /
%          A8 pin note.)
% Also: year-ended CPI trough for the 100bp monetary shock (4q rolling sum of pi_au),
% needed for the RDP Sec 7.4 claim refresh.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;

function [T,R] = buildTR(M_, ys, n, ne)
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    J0 = g1(:, n+1:2*n); Jm1 = g1(:, 1:n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
end

H = 200;
gvi = @(v) find(strcmp(M_.endo_names,v),1);
iQ = gvi('ln_Q'); ipi = gvi('pi_au');

% ---- Exp 1: +1% pop (current rho_pop) ----
[T,R] = buildTR(M_, ys, n, ne);
rho_pop_val = M_.params(strcmp(M_.param_names,'rho_pop'));
jp = find(strcmp(M_.exo_names,'eps_pop_bar'),1);
sh = 0.01*(1-rho_pop_val);
Y = zeros(n,H); Y(:,1) = R(:,jp)*sh; for t=2:H, Y(:,t)=T*Y(:,t-1); end
q = Y(iQ,:)*100;
fprintf('\n+1%% pop (eps_pop_bar one-off %.6f, rho_pop=%.4f): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio %.3f\n', sh, rho_pop_val, q(40), q(200), q(200)/1.0);

% ---- Exp 2: +1% trend hours (rho_hstar := 1) ----
ih = find(strcmp(M_.param_names,'rho_hstar'),1);
old = M_.params(ih); M_.params(ih) = 1.0;
[T2,R2] = buildTR(M_, ys, n, ne);
jh = find(strcmp(M_.exo_names,'eps_hstar'),1);
Y = zeros(n,H); Y(:,1) = R2(:,jh)*0.01; for t=2:H, Y(:,t)=T2*Y(:,t-1); end
q = Y(iQ,:)*100;
fprintf('+1%% trend hours (eps_hstar 0.01, rho_hstar:=1 override): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio %.3f\n', q(40), q(200), q(200)/1.0);
M_.params(ih) = old;

% ---- year-ended CPI trough, 100bp eps_i ----
[T,R] = buildTR(M_, ys, n, ne);
stdv = sqrt(diag(M_.Sigma_e)); ji = find(strcmp(M_.exo_names,'eps_i'),1);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*(0.25/stdv(ji)); for t=2:H, Y(:,t)=T*Y(:,t-1); end
piv = Y(ipi,:);   % percent-class %/q, no x100
ye = piv(4:end) + piv(3:end-1) + piv(2:end-2) + piv(1:end-3);
[ym,yq] = min(ye);
fprintf('100bp eps_i: year-ended CPI trough %+.4f pp @Q%d (4q sum of pi_au)\n', ym, yq+3);
