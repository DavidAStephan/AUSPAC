% diag_rebuild_state.m -- test the ECBMC_REARCH_SKETCH findings against the CURRENT (post-F2) model.
% The sketch (finding B) said the un-damped expenditure gap yhat_E DRIFTS permanently for eps_g (+0.14%)
% and eps_wdr (+0.085%). Test whether the b0_g govt level-EC + kappa_xq export-capacity now make them REVERT.
% Also report the current monetary, max|eig|, and the per-shock yhat_au-vs-yhat_E (production-vs-expenditure) wedge.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1); row=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jx=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jx); sv=sqrt(diag(M_.Sigma_e));
fprintf('\n max|eig(T)| = %.6f\n', max(abs(eig(T))));
shocks={'eps_i','eps_g','eps_wdr','eps_pcom','eps_q'};
H=420;
fprintf('\n REVERSION of the un-damped expenditure gap yhat_E + production gap yhat_au (x100%%):\n');
fprintf('   sketch finding B: eps_g +0.14%% & eps_wdr +0.085%% PERMANENT drift -- cured now?\n');
fprintf(' %-9s | %-26s | %-26s\n','shock','yhat_E (Q1/Q40/Q200/Q400)','yhat_au (Q1/Q40/Q200/Q400)');
for k=1:numel(shocks)
  j=find(strcmp(M_.exo_names,shocks{k}),1); if isempty(j), continue; end
  Y=zeros(n,H); Y(:,1)=R(:,j)*sv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
  yE=Y(row('yhat_E'),:)*100; yA=Y(row('yhat_au'),:)*100;
  fprintf(' %-9s | %+6.3f %+6.3f %+6.3f %+6.3f | %+6.3f %+6.3f %+6.3f %+6.3f\n', shocks{k}, ...
     yE(1),yE(40),yE(200),yE(400), yA(1),yA(40),yA(200),yA(400));
end
% P0a: the FREE Divisia residual gap yhat_div (no theta_E EC) -- the Phase-5 feasibility test
fprintf('\n P0a FREE-Divisia residual gap yhat_div (NO theta_E EC anchor) -- reverts WITHOUT the crutch?\n');
fprintf(' %-9s | %-34s\n','shock','yhat_div (Q1/Q40/Q200/Q400/Q800)');
for k=1:numel(shocks)
  j=find(strcmp(M_.exo_names,shocks{k}),1); if isempty(j), continue; end
  Y=zeros(n,820); Y(:,1)=R(:,j)*sv(j); for t=2:820, Y(:,t)=T*Y(:,t-1); end
  yd=Y(row('yhat_div'),:)*100;
  fprintf(' %-9s | %+7.3f %+7.3f %+7.3f %+7.3f %+7.3f\n', shocks{k}, yd(1),yd(40),yd(200),yd(400),yd(800));
end
fprintf('\n (reversion = Q400 ~ 0; drift = Q400 stays nonzero. yhat_au=production gap, yhat_E=expenditure gap.)\n');
fprintf('====================================================================\n');
