% irf_tot_perm.m -- permanent-ToT (eps_tot_perm) IRF probe for the RER-trend (s_bar) Dutch-disease wiring.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
J0 = g1(:,n+1:2*n); T = -(J0 \ g1(:,1:n)); R = -(J0 \ g1(:,3*n+1:3*n+ne));
gi = @(v) find(strcmp(M_.endo_names, v),1);
ei = find(strcmp(M_.exo_names,'eps_tot_perm'),1);
H = 200; Y = zeros(n,H); shk = zeros(ne,1); shk(ei)=1;   % unit (1.0) permanent ToT shock
Y(:,1) = R*shk;
for t=2:H, Y(:,t) = T*Y(:,t-1); end
vars = {'pcom_bar','s_bar','s_gap','ln_x_eq','ln_x_level','x_gap','dln_x_nonres','dln_x_res',...
        'ln_m_ne_eq','ln_m_ne_level','ln_m_level','ln_QN_m','e_level','yhat_au'};
hz = [1 4 8 20 40 80 200];
fprintf('\n===== eps_tot_perm (unit=1.0) IRF, REGIME=0 =====\n');
fprintf('%-14s', 'var'); for h=hz, fprintf('Q%-7d',h); end; fprintf('\n');
for k=1:numel(vars)
  r = gi(vars{k}); fprintf('%-14s', vars{k});
  for h=hz, fprintf('%-8.4f', Y(r,h)); end; fprintf('\n');
end
% cumulated non-resource export level (dln_x_nonres is a growth; SS drift removed via the gap)
rnr = gi('dln_x_nonres'); cum = cumsum(Y(rnr,:));
fprintf('%-14s', 'X_nonres(cum)'); for h=hz, fprintf('%-8.4f', cum(h)); end; fprintf('\n');
rm = gi('ln_m_level'); fprintf('(imports level=ln_m_level above)\n');
fprintf('================================================\n');
