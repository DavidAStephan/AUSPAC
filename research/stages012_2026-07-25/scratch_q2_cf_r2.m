% Q2 sigma_q counterfactual, REGIME=2 (HYBRID) and REGIME=1 (full-MCE): BK feasibility only.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
flags = getenv('Q2_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph nolog noclearall fast']);
ix=find(strcmp(M_.param_names,'sigma_q'),1);
fprintf('\n[q2 %s] baseline sigma_q=%.6g  nsfwrd=%d\n', flags, M_.params(ix), M_.nsfwrd);
for s=[0.0042 0.0059 0.00799017 0.00827053 0.0090 0.0120]
  M_.params(ix)=s;
  try
    [dr,info]=resol(0,M_,options_,oo_.dr,oo_.steady_state,oo_.exo_steady_state,oo_.exo_det_steady_state);
    ev=dr.eigval; ev=ev(isfinite(ev));
    nexp=sum(abs(ev)>1+1e-6); me=max(abs(ev));
    ok = isfield(dr,'ghx') && ~isempty(dr.ghx) && all(isfinite(dr.ghx(:)));
    fprintf('sigma_q=%.8f  info=%d  solved=%d  n_exp=%d  nfwd=%d  max|eig|=%.6g\n', ...
       s, info(1), ok, nexp, M_.nsfwrd, me);
  catch ME
    fprintf('sigma_q=%.8f  THREW: %s\n', s, ME.message);
  end
end
M_.params(ix)=0.0042;
