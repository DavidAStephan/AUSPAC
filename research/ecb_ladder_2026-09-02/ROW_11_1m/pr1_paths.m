% pr1_paths -- production REGIME=1 (full MCE) and REGIME=0 benchmark paths for row 11.25, on a SCRATCH COPY of dynare/ (dynare/ untouched).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
cd(fileparts(mfilename('fullpath')));
q = [4 8 12 20 40 80 120 200];
for reg = [1 0]
  global M_ options_ oo_ %#ok<GVMIS,TLEV>
  eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
  dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
  endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1);
  for sh = {'eps_i', 'eps_tot_perm'}
    j = find(strcmp(cellstr(M_.exo_names), sh{1})); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
    Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    if strcmp(sh{1},'eps_i'), Y = Y*(0.25/Y(gi('i_au'),1)); else, Y = Y*(10/Y(gi('pcom_bar'),399)); end
    g = @(n) ifr(gi(n), Y);
    L = {'100 u_gap', 100*g('u_gap'); 'wage lvl % (cum pi_w)', cumsum(g('pi_w')); 'pi_w', g('pi_w'); 'pi_au', g('pi_au'); 'pv_u_gap_mce', g('pv_u_gap_mce'); 'pv_u_gap', g('pv_u_gap'); ...
         'pv_anchor_ugap', g('pv_anchor_ugap'); '100 n_hat', 100*g('n_hat'); '100 ln_n_level', 100*g('ln_n_level'); '100 yhat_nm_dem', 100*g('yhat_nm_dem'); '100 ln_K_nm', 100*g('ln_K_nm'); 'i_gap', g('i_gap'); '100 ln_C', 100*g('ln_C'); '100 ln_Q', 100*g('ln_Q'); ...
         'pac_exp_n_nm', g('pac_expectation_pac_n_nm')};
    fprintf('PR1 REGIME=%d %s  Q %s\n', reg, sh{1}, mat2str(q));
    for r = 1:size(L,1), x = L{r,2}; fprintf(['PR1   %-22s' repmat(' %+9.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
  end
  ev = abs(eig(full(dr.ghx(ns+(1:(np+nb)), :)))); ev = sort(ev,'descend'); fprintf('PR1 REGIME=%d top |eig| %s\n', reg, mat2str(ev(1:4)',6));
end
function r = ifr(i, Y)
if isempty(i), r = nan(1,size(Y,2)); else, r = Y(i,:); end
end
