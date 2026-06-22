% sweep_kappa_w_consistency.m -- route #3 consistency half (wage block).
% On the production model (lambda_i_belief=0.1, REGIME=0), re-solve at different kappa_w
% to find the DATA-CONSISTENT slope (the one whose wage->price transmission matches the
% OLS, i.e. kappa_w applied to the model's pv_u_gap reproduces 0.343/pp on u_gap) and
% report where its 100bp IRF lands vs peers. kappa_w is a parameter -> no recompile.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog
n=M_.endo_nbr; ne=M_.exo_nbr; ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.25/stdv(ji); H=200;
rv=M_.dynamic_g1_sparse_rowval; cv=M_.dynamic_g1_sparse_colval; cp=M_.dynamic_g1_sparse_colptr;
p0=M_.params; ik=find(strcmp(M_.param_names,'kappa_w'),1);
vidx=@(nm) find(strcmp(M_.endo_names,nm),1);
peak=@(v) v(find(abs(v)==max(abs(v)),1));
fprintf('\nproduction kappa_w = %.2f (fraction; =0.343/pp x100)\n',p0(ik));

% measure the model's effective wage transmission per unit u_gap at production kappa_w,
% then the data-consistent slope = production * (0.343 / measured-per-pp-transmission)
fprintf('\n%-26s %8s %8s %8s %8s %8s\n','kappa_w (frac /pp)','CPI pa','VAdef','wage','u_gap%','yhat%');
for kw = [34.32 68.64 125 200 330]
  P=p0; P(ik)=kw;
  g1=full(au_pac.dynamic_g1(yy0,x0,P,ys,rv,cv,cp));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
  Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  cpi=peak(Y(vidx('pi_au'),:))*4; vad=peak(Y(vidx('piQ'),:))*4; wg=peak(Y(vidx('pi_w'),:))*4;
  ug = vidx('u_gap'); if isempty(ug), ug=vidx('u_hat'); end
  ugp = ''; if ~isempty(ug), ugp=sprintf('%+.4f',peak(Y(ug,:))*100); end
  yh=peak(Y(vidx('yhat_au'),:))*100;
  fprintf('%-26s %+8.3f %+8.3f %+8.3f %8s %+8.3f\n', sprintf('%.1f (%.3f/pp)',kw,kw/100), cpi,vad,wg,ugp,yh);
end
fprintf('\nPeer bands: CPI -0.09..-0.45 (FR-BDF..ECB-BASE) ; wage ~-0.2..-0.5 ; VA-defl -0.05..-0.33.\n');
