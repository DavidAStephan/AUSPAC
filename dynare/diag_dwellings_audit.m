% diag_dwellings_audit.m -- dwellings-block audit numerics (REGIME=0).
% (1) GDP-P/GDP-E reconciliation (sd_gap) for housing/consumption shocks -- is dwelling VA dropped
%     from GDP-P under eps_c (the beta_nmk_c-analogue seam)?  (2) dwelling potential/VA reversion after
%     housing shocks (eps_ih/eps_ph) -- any permanent level shift?  (3) the eps_lambdaN_LR -> dwelling-VA effect.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
row=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
irf=@(sh,H) irf_path(T,R,stdv,M_,sh,H,n);
pk=@(Y,v) Y(row(v), find(abs(Y(row(v),:))==max(abs(Y(row(v),:))),1))*100;

% (1) reconciliation per housing/consumption shock
shocks={'eps_c','eps_ih','eps_ph','eps_q_dw','eps_pdw','eps_lambdaN_LR'};
fprintf('\n=== (1) GDP-P vs GDP-E reconciliation, housing/consumption shocks (x100%%, peaks) ===\n');
fprintf('  %-10s | %9s %9s %9s | %10s %10s\n','shock','yhat_au','yhat_E','sd_gap','ln_Q_dw','ln_QN_dw');
for k=1:numel(shocks)
  Y=irf(shocks{k},400); if isempty(Y), continue; end
  fprintf('  %-10s | %+9.4f %+9.4f %+9.4f | %+10.4f %+10.4f\n', shocks{k}, ...
     pk(Y,'yhat_au'),pk(Y,'yhat_E'),pk(Y,'sd_gap'),pk(Y,'ln_Q_dw'),pk(Y,'ln_QN_dw'));
end

% (2) reversion of dwelling potential/VA after eps_ih and eps_ph (long horizon)
fprintf('\n=== (2) dwelling reversion: ln_QN_dw & ln_Q_dw over horizons (x100%%) ===\n');
for sh={'eps_ih','eps_ph'}
  Y=irf(sh{1},600); v1=Y(row('ln_QN_dw'),:)*100; v2=Y(row('ln_Q_dw'),:)*100; v3=Y(row('ln_K_dw'),:)*100;
  fprintf('  %-8s  Q:   ', sh{1});
  for q=[4 20 60 120 300 600], fprintf('%6d ',q); end; fprintf('\n');
  fprintf('   ln_QN_dw      '); for q=[4 20 60 120 300 600], fprintf('%6.3f ',v1(q)); end; fprintf('\n');
  fprintf('   ln_Q_dw       '); for q=[4 20 60 120 300 600], fprintf('%6.3f ',v2(q)); end; fprintf('\n');
  fprintf('   ln_K_dw       '); for q=[4 20 60 120 300 600], fprintf('%6.3f ',v3(q)); end; fprintf('\n');
end
fprintf('====================================================================\n');

function Y=irf_path(T,R,stdv,M_,sh,H,n)
  j=find(strcmp(M_.exo_names,sh),1); if isempty(j), Y=[]; return; end
  Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
