% diag_taylor_ab.m -- Phase-3 A/B: STRONG_TAYLOR=1 (alpha_i_live 0.3001->1.04, live rule only).
% Reports monetary IRF + reversion + max|eig| + non-monetary peaks, to compare vs the default.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 -DSTRONG_TAYLOR=1 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1); row=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jx=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jx); sv=sqrt(diag(M_.Sigma_e));
fprintf('\n=== STRONG_TAYLOR=1 (alpha_i_live=1.04) ===\n max|eig(T)| = %.6f\n', max(abs(eig(T))));
% 100bp eps_i monetary IRF
ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.01/sv(ji);
Y=zeros(n,400); Y(:,1)=R(:,ji)*sv(ji)*sc; for t=2:400, Y(:,t)=T*Y(:,t-1); end
yv=Y(row('yhat_au'),:)*100; [~,q]=max(abs(yv));
fprintf(' 100bp eps_i: yhat_au peak %+.4f%% @Q%d (end %+.4f%%) ; s_gap peak %+.4f%%\n', ...
        yv(q),q,yv(end), max(abs(Y(row('s_gap'),:)*100)).*sign(Y(row('s_gap'),find(abs(Y(row('s_gap'),:))==max(abs(Y(row('s_gap'),:))),1))));
% non-monetary peaks (1-std)
fprintf(' non-monetary yhat_au peaks (1-std):\n');
for sh={'eps_g','eps_pcom','eps_q','eps_wdr','eps_q_us'}
  j=find(strcmp(M_.exo_names,sh{1}),1); if isempty(j), continue; end
  Yk=zeros(n,400); Yk(:,1)=R(:,j)*sv(j); for t=2:400, Yk(:,t)=T*Yk(:,t-1); end
  v=Yk(row('yhat_au'),:)*100; [~,p]=max(abs(v));
  fprintf('   %-9s yhat_au %+.4f%% @Q%d (end %+.4f%%)\n', sh{1}, v(p),p, v(end));
end
fprintf('==================================================\n');
