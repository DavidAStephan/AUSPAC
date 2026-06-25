% probe_d2y.m -- OPTION-A endogenous leverage calibration. House-price shock (leverage build-up +
% debt-service drag offsetting the wealth boost) and stamp-duty shock (OTC->house-price->debt link).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
stdv=sqrt(diag(M_.Sigma_e));
jph=find(strcmp(M_.exo_names,'eps_ph'),1);
jst=find(strcmp(M_.exo_names,'eps_stamp'),1);
function [T,R]=getTR(M_,ss,n,ne)
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
end
combos = [0.0 0.0; 0.03 0.05; 0.03 0.10; 0.05 0.10];
for c=1:size(combos,1)
  set_param_value('kappa_d2y_ph', combos(c,1)); set_param_value('kappa_dsr_d2y', combos(c,2));
  [T,R]=getTR(M_,ss,n,ne);
  H=200;
  % house-price shock, scaled to ph_gap ~ +5% peak
  Yp=zeros(n,H); Yp(:,1)=R(:,jph)*stdv(jph); for t=2:H,Yp(:,t)=T*Yp(:,t-1);end
  php=Yp(ri('ph_gap'),:)*100; sc=5/max(php); Yp=Yp*sc;
  ph=Yp(ri('ph_gap'),:)*100; d2=Yp(ri('d2y_gap'),:)*100; ds=Yp(ri('DSR_gap'),:)*100;
  wl=Yp(ri('wealth_gap'),:)*100; lc=Yp(ri('ln_C'),:)*100;
  fprintf('\n#### kappa_d2y_ph=%.2f kappa_dsr_d2y=%.2f ####\n', combos(c,1),combos(c,2));
  fprintf('  HOUSE-PRICE(+5%% ph): ph@Q8 %+0.3f  d2y@Q8 %+0.3f  DSR@Q8 %+0.3f  wealth@Q12 %+0.3f  lnC@Q12 %+0.3f\n', ph(8),d2(8),ds(8),wl(12),lc(12));
  % stamp-duty shock 1pp (OTC->debt)
  Ys=zeros(n,H); Ys(:,1)=R(:,jst)*(0.01); for t=2:H,Ys(:,t)=T*Ys(:,t-1);end
  ph2=Ys(ri('ph_gap'),:)*100; d22=Ys(ri('d2y_gap'),:)*100; ds2=Ys(ri('DSR_gap'),:)*100; lc2=Ys(ri('ln_C'),:)*100;
  fprintf('  STAMP-DUTY(+1pp):   ph@Q8 %+0.3f  d2y@Q8 %+0.3f  DSR@Q8 %+0.3f  lnC@Q12 %+0.3f  (duty->price down->less debt)\n', ph2(8),d22(8),ds2(8),lc2(12));
end
