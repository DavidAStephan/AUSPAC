% irf_gdp_pe.m -- quarterly profile of the 100bp monetary (eps_i) IRF for the three GDP measures:
%   GDP (headline)         = yhat_au                       (production/demand hybrid; incl. stockbuilding)
%   GDP-P (VA production)   = yhat_au - iv_gap              (VA-weighted realised sector output, ex-stockbuilding)
%   GDP-E (expenditure)    = yhat_E                        (the report-only C+I+G+X-M accumulator)
% Production VAR (REGIME=0). Quantities x100 -> percent.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
     M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
J0=g1(:,n+1:2*n); T=-(J0\g1(:,1:n)); R=-(J0\g1(:,3*n+1:3*n+ne));
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.25/stdv(ji);
H=40; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
rr=@(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;
ya=rr('yhat_au'); iv=rr('iv_gap'); yE=rr('yhat_E'); gP=ya-iv;
fprintf('\n===== 100bp eps_i monetary IRF: GDP measures (%%, quarterly) =====\n');
fprintf(' Q | GDP(yhat_au)  GDP-P(VA,ex-iv)  GDP-E(yhat_E) | inventories(iv_gap)\n');
for q=1:24, fprintf('%2d |  %+8.4f      %+8.4f       %+8.4f   |  %+8.4f\n', q, ya(q), gP(q), yE(q), iv(q)); end
[~,qa]=max(abs(ya)); [~,qE]=max(abs(yE)); [~,qP]=max(abs(gP));
fprintf('troughs: GDP %+.4f @Q%d | GDP-P %+.4f @Q%d | GDP-E %+.4f @Q%d\n', ya(qa),qa, gP(qP),qP, yE(qE),qE);
fprintf('Q40: GDP %+.4f | GDP-P %+.4f | GDP-E %+.4f\n', ya(end), gP(end), yE(end));
