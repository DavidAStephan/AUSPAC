% diag_gdp_pe_decomp.m -- WHY do GDP-E (yhat_E) and GDP-P (yhat_au) diverge under a 100bp eps_i?
% Decomposes both accumulators into their component LEVEL-gap contributions (cumsum of the dln IRFs,
% which are already deviation = (dln - g)), so we can localise the wedge. Production VAR (REGIME=0).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
     M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
J0=g1(:,n+1:2*n); T=-(J0\g1(:,1:n)); R=-(J0\g1(:,3*n+1:3*n+ne));
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); sc=0.25/stdv(ji);
H=40; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
ir=@(v) Y(find(strcmp(M_.endo_names,v),1),:);          % raw deviation IRF
P=@(nm) M_.params(strcmp(M_.param_names,nm));
cs=@(x) cumsum(x);                                      % cumulate growth-gap -> level gap

% component level gaps (cumsum of dln deviation IRFs)
gc=cs(ir('dln_c')); gib=cs(ir('dln_ib')); gih=cs(ir('dln_ih'));
gg=cs(ir('dln_g')); gx=cs(ir('dln_x')); gm=cs(ir('dln_m')); gibm=cs(ir('dln_ib_m'));
iv=ir('iv_gap');

% ---- GDP-E (yhat_E) leg decomposition: gross weights, -w_m imports, (1-w_nm_g)*w_g govt, +iv ----
E_c=P('w_c')*gc; E_ib=P('w_ib')*gib; E_ih=P('w_ih')*gih;
E_g=(1-P('w_nm_g'))*P('w_g')*gg; E_x=P('w_x')*gx; E_m=-P('w_m')*gm; E_iv=iv;
E_sum=E_c+E_ib+E_ih+E_g+E_x+E_m+E_iv;

% ---- GDP-P market term (yhat_nm_resid) leg decomposition: VA-content m_i*w_i, carve mining capex, EC, potential, absorption
m_c=P('m_c');m_ib=P('m_ib');m_ih=P('m_ih');m_g=P('m_g');m_x=P('m_x');
Pm_c=P('w_c')*m_c*gc; Pm_ib=P('w_ib')*m_ib*(gib-P('w_ib_m')*gibm); Pm_ih=P('w_ih')*m_ih*gih;
Pm_g=P('w_g')*m_g*gg; Pm_x=P('w_x')*m_x*gx;
rs_=ir('yhat_nm_resid'); EC=-P('theta_dem')*cs([0 rs_(1:end-1)]);   % -theta_dem*resid(-1) cumulated
absb=-P('kappa_mqc')*(ir('qn_m_abs')/100);
pot=-P('w_qn_nm')*ir('ln_QN_nm');
resid=ir('yhat_nm_resid');

fprintf('\n===== GDP-E vs GDP-P (market term) decomposition, 100bp eps_i (%%) =====\n');
fprintf('         | yhat_E   yhat_au | Ediff (E-Pmkt at same wt base, =import/EC/wt wedge)\n');
ya=ir('yhat_au')*100; yE=ir('yhat_E')*100;
for q=[2 4 6 8 10 12 14 16 18 20 24 30 40]
  fprintf(' Q%-2d     | %+7.3f %+7.3f\n',q,yE(q),ya(q)); end
fprintf('\n-- GDP-E (yhat_E) component LEVEL contributions (%%) --\n');
fprintf(' Q  |    C       Ib      Ih      G       X       -M      iv   |  sum    yhat_E\n');
for q=[4 10 18 24 40]
  fprintf('%3d | %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f | %+6.3f %+6.3f\n', q, ...
    100*E_c(q),100*E_ib(q),100*E_ih(q),100*E_g(q),100*E_x(q),100*E_m(q),100*E_iv(q),100*E_sum(q),yE(q)); end
fprintf('\n-- GDP-P market term (yhat_nm_resid) contributions (%%) --\n');
fprintf(' Q  |   C_va   Ib_va  Ih_va   G_va    X_va    EC      absorp  -pot  | resid\n');
for q=[4 10 18 24 40]
  fprintf('%3d | %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f %+6.3f | %+6.3f\n', q, ...
    100*Pm_c(q),100*Pm_ib(q),100*Pm_ih(q),100*Pm_g(q),100*Pm_x(q),100*EC(q),100*absb(q),100*pot(q),100*resid(q)); end
% the wedge pieces
fprintf('\n-- WEDGE SOURCES at Q18 (%%) --\n');
q=18;
gross_exX = 100*(E_c(q)+E_ib(q)+E_ih(q)+E_x(q)); va_exX=100*(Pm_c(q)+Pm_ib(q)+Pm_ih(q)+Pm_x(q));
fprintf('  domestic+export demand: gross-weight=%+.3f  VA-content-weight=%+.3f  (wt wedge=%+.3f)\n', gross_exX, va_exX, gross_exX-va_exX);
fprintf('  import leg -w_m*M = %+.3f (E only) ; govt: E=%+.3f vs P_va=%+.3f\n', 100*E_m(q),100*E_g(q),100*Pm_g(q));
fprintf('  error-correction term (P only) = %+.3f ; absorption(P only)=%+.3f\n', 100*EC(q),100*absb(q));
