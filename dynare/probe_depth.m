% probe_depth.m -- DEPTH of the monetary->investment->capital response (VAR/backward T/R).
% How big is the business-investment trough per 100bp, what drives it (user-cost chain
% uc_k -> rKB_hat -> ib_hat), and how does it compare to references (ECB-(RE)BASE biz inv -3.1%)?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ji=find(strcmp(M_.exo_names,'eps_i'),1); stdv=sqrt(diag(M_.Sigma_e)); sc=0.25/stdv(ji);
H=400; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H,Y(:,t)=T*Y(:,t-1);end
P=@(v) M_.params(strcmp(M_.param_names,v));
fprintf('\nKEY PARAMS: sigma_nm=%.3f (CES sub elast, loads ib_hat) | a_rKB_uc=%.1f (uc-gap loading on rKB_hat) | b3_ib=%.3f (output accel)\n', P('sigma_nm'),P('a_rKB_uc'),P('b3_ib'));
fprintf('             rho_ib_aux=%.3f | rho_rKB_aux=%.3f | b0_ib=%.3f (ECM speed)\n', P('rho_ib_aux'),P('rho_rKB_aux'),P('b0_ib'));
% report peak/trough of the transmission chain (x100 for fraction-class, x1 for percent-class rate)
fprintf('\nMONETARY 100bp transmission chain (trough or peak, with quarter):\n');
chain={'i_au',1,'pol rate (pp, peak)'; 'uc_k',1,'user cost (pp/q, peak)'; 'rKB_hat',100,'rKB_hat (x100, peak)';
       'ib_hat',100,'investment TARGET (x100, trough)'; 'dln_ib',100,'investment GROWTH (x100, trough)';
       'ln_ib_level_nm',100,'investment LEVEL % (trough)'; 'ln_K_nm',100,'capital % (trough)'; 'yhat_au',100,'output gap % (trough)'};
for c=1:size(chain,1)
  r=ri(chain{c,1}); if isempty(r), fprintf('  %-16s absent\n',chain{c,1}); continue; end
  s=Y(r,:)*chain{c,2};
  [mn,tn]=min(s); [mx,tx]=max(abs(s)); tt=find(abs(s)==mx,1);
  fprintf('  %-16s peak|trough %+8.4f @Q%-3d   %s\n', chain{c,1}, s(tt), tt, chain{c,3});
end
fprintf('\nBENCHMARK biz-investment trough (per 100bp): AUSPAC ln_ib_level_nm vs ECB-(RE)BASE ~-3.1%% @q10 (Fig 3).\n');
