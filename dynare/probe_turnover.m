% probe_turnover.m -- C1 unification: a STAMP-DUTY shock suppresses turnover (lock-in) -> BOTH OTC and
% new mortgage debt fall, sourced from one turnover drop. And a pure TURNOVER shock moves both together.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
stdv=sqrt(diag(M_.Sigma_e));
jst=find(strcmp(M_.exo_names,'eps_stamp'),1);
jto=find(strcmp(M_.exo_names,'eps_to'),1);
gp=@(Y,v,t) Y(ri(v),t)*100;
H=120;
% --- STAMP-DUTY +1pp: the unification ---
Ys=zeros(n,H); Ys(:,1)=R(:,jst)*0.01; for t=2:H,Ys(:,t)=T*Ys(:,t-1);end
fprintf('\n=== STAMP-DUTY +1pp: lock-in -> turnover -> {OTC, debt} (the C1 unification) ===\n');
fprintf('  %-10s %9s %9s %9s %9s\n','x100','Q2','Q4','Q8','Q20');
for v={'tau_stamp_gap','ph_gap','to_gap','iotc_gap','d2y_gap'}
  s=Ys(ri(v{1}),:)*100; fprintf('  %-10s %+9.4f %+9.4f %+9.4f %+9.4f\n', v{1}, s(2),s(4),s(8),s(20));
end
fprintf('  => higher stamp duty: turnover DOWN -> OTC (iotc_gap) DOWN and new debt (d2y_gap) DOWN, both from the SAME turnover drop.\n');
% --- pure TURNOVER shock: both move together ---
Yt=zeros(n,H); Yt(:,1)=R(:,jto)*stdv(jto); for t=2:H,Yt(:,t)=T*Yt(:,t-1);end
fprintf('\n=== TURNOVER shock (eps_to): OTC and debt move TOGETHER ===\n');
fprintf('  to_gap@Q2 %+0.3f  iotc_gap@Q2 %+0.3f  d2y_gap@Q8 %+0.3f  (both ride on turnover)\n', gp(Yt,'to_gap',2), gp(Yt,'iotc_gap',2), gp(Yt,'d2y_gap',8));
