addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
flags=getenv('Q2_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph nolog noclearall fast']);
ix=find(strcmp(M_.param_names,'sigma_q'),1);
vl={'yhat_au';'ln_Q';'s_gap';'u_gap'};
options_.irf=200; options_.nograph=true; options_.noprint=true;
for s=[0.0042 0.00799017 0.0090 0.0100]
  M_.params(ix)=s;
  [info,oo_,options_,M_]=stoch_simul(M_,options_,oo_,vl);
  sc=0.25/sqrt(M_.Sigma_e(find(strcmp(M_.exo_names,'eps_i')),find(strcmp(M_.exo_names,'eps_i'))));
  yh=100*sc*oo_.irfs.yhat_au_eps_i(:); lq=100*sc*oo_.irfs.ln_Q_eps_i(:);
  [a,ai]=min(yh); [b,bi]=min(lq);
  sg=100*sc*oo_.irfs.s_gap_eps_i(:); [~,si]=max(abs(sg));
  ug=100*sc*oo_.irfs.u_gap_eps_i(:); [~,ui]=max(abs(ug));
  fprintf('[FWD %s] sigma_q=%.8f info=%d | yhat_au %+.4f@Q%d | ln_Q %+.4f@Q%d | s_gap %+.3f@Q%d | u_gap %+.4f@Q%d\n', ...
    flags,s,info(1),a,ai,b,bi,sg(si),si,ug(ui),ui);
end
