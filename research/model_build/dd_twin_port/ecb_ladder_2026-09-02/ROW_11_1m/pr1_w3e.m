% pr1_w3e -- production REGIME=1's own analogue of the auspac's PF wall W3e: under the PERMANENT commodity shock (pcom_bar @Q399 = 10), each
% MCE PAC expectation's late-window |value| (mean Q186-190, the auspac's Wrev) over its peak |value|. The auspac's wall is 5e-2 for ec >= 0.05.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
cd(fileparts(mfilename('fullpath')));
global M_ options_ oo_ %#ok<GVMIS,TLEV>
dynare au_pac.mod -DREGIME=1 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
for sh = {'eps_tot_perm', 'eps_i'}
  j = find(strcmp(cellstr(M_.exo_names), sh{1})); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
  Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
  pe = endo(startsWith(endo, 'pac_expectation_pac_'));
  fprintf('PR1W3E %s: PAC expectation  peak|.|  mean|Q186-190|  ratio (auspac wall 5e-2)\n', sh{1});
  for k = 1:numel(pe)
    x = Y(gi(pe{k}), 1:T); pk = max(abs(x(1:190))); lt = mean(abs(x(186:190)));
    fprintf('PR1W3E   %-32s %.3e  %.3e  %.3e\n', pe{k}, pk, lt, lt/max(pk,eps));
  end
end
