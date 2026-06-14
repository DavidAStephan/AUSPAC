% test_gdpE_rebuild.m -- does the rebuilt GDP-E (yhat_E = ln_Q_E - ln_QN) reconcile with GDP-P (yhat_au)?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
     M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
J0=g1(:,n+1:2*n); T=-(J0\g1(:,1:n)); R=-(J0\g1(:,3*n+1:3*n+ne));
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.25/stdv(ji);
rg=@(v) find(strcmp(M_.endo_names,v),1);
% --- bit-identity: yhat_au monetary peak must still be -0.3366%@Q10 ---
H=200; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
ya=Y(rg('yhat_au'),:)*100; yE=Y(rg('yhat_E'),:)*100; sd=Y(rg('sd_gap'),:)*100;
[pk,q]=max(abs(ya));
fprintf('\n[bit-identity] yhat_au peak %+.4f%% @Q%d  (expect -0.3366 @Q10)\n', ya(q), q);
fprintf('\n===== 100bp eps_i: GDP-P (yhat_au) vs rebuilt GDP-E (yhat_E) =====\n Q |  GDP-P     GDP-E    sd_gap\n');
for qq=[2 4 6 8 10 12 16 20 24 30 40 60 100], fprintf('%3d | %+7.4f %+7.4f %+7.4f\n',qq,ya(qq),yE(qq),sd(qq)); end
fprintf('corr over 200q = %.4f\n', corr(ya', yE'));
% --- stationarity of sd_gap + stochastic moments ---
rng(12345); Hs=6000; bn=1000; Ys=zeros(n,Hs); for t=2:Hs, Ys(:,t)=T*Ys(:,t-1)+R*(stdv.*randn(ne,1)); end
Ys=Ys(:,bn+1:end); ga=Ys(rg('yhat_au'),:); gE=Ys(rg('yhat_E'),:); gsd=Ys(rg('sd_gap'),:);
fprintf('\n[stochastic] std(GDP-P)=%.4f  std(GDP-E)=%.4f  std(sd_gap)=%.4f  ratio sd/GDP-P=%.3f  corr=%.4f\n', ...
        std(ga)*100, std(gE)*100, std(gsd)*100, std(gsd)/std(ga), corr(ga',gE'));
% is sd_gap stationary? (it should revert; eyeball |sd| at long horizon of the monetary IRF)
fprintf('[stationarity] monetary sd_gap: Q40 %+.4f, Q100 %+.4f, Q200 %+.4f (want -> 0)\n', sd(40), sd(100), sd(200));
