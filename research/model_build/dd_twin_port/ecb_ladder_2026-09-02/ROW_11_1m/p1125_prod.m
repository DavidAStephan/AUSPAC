% p1125_prod -- ROW 11.25 M2: production's own eps_i long-run capital / rate / u / demand-gap paths (REGIME=0, 100bp i_au Q1 = 0.25) beside the loop
% the auspac's live-target build diverges on. Measurement only; dynare/ recompiled at REGIME=0 at exit.
REPO = '/Users/davidstephan/Documents/AUSPAC';
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
cd(fullfile(REPO,'dynare')); global M_ options_ oo_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_i')); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (0.25/Y(gi('i_au'),1));
q = [8 20 40 80 120 160 200];
g = @(n) Y(gi(n),:);
L = {'100 ln_K_nm', 100*g('ln_K_nm'); '100 ln_QN_nm', 100*g('ln_QN_nm'); '100 yhat_nm_dem', 100*g('yhat_nm_dem'); '100 n_hat', 100*g('n_hat'); '100 u_gap', 100*g('u_gap'); 'i_gap', g('i_gap'); '100 ln_Q', 100*g('ln_Q'); 'pi_w', g('pi_w')};
fprintf('P1125PROD eps_i REGIME=0  Q %s\n', mat2str(q));
for r = 1:size(L,1), x = L{r,2}; fprintf(['P1125PROD   %-16s' repmat(' %+9.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
fprintf('P1125PROD params beta_u %.4f lambda_i %.4f a_n_y %.4f rho_n_aux %.4f w_qn_nm %.4f\n', pp('beta_u'), pp('lambda_i'), pp('a_n_y'), pp('rho_n_aux'), pp('w_qn_nm'));
[vv, ~] = eig(dr.ghx(np+nb>0 & true(size(dr.ghx,1),1), :)); %#ok<ASGLU>
ev = abs(eig(dr.ghx(ns+(1:(np+nb)), :))); fprintf('P1125PROD largest |eig| of the state transition: %.6f %.6f %.6f\n', maxk(ev,3));
cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('P1125PROD DONE\n');
