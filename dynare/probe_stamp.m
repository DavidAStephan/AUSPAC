% probe_stamp.m -- OTC-B: does a STAMP-DUTY shock capitalize into house prices -> housing wealth ->
% consumption? And is the MONETARY IRF still bit-identical (eps_stamp=0 under eps_i)? VAR/backward T/R.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
ri=@(v) find(strcmp(M_.endo_names,v),1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
stdv=sqrt(diag(M_.Sigma_e));
js=find(strcmp(M_.exo_names,'eps_stamp'),1);
ji=find(strcmp(M_.exo_names,'eps_i'),1);
% --- stamp-duty shock scaled to a 1pp peak in tau_stamp_gap ---
sc = 0.01/stdv(js); H=240; Y=zeros(n,H); Y(:,1)=R(:,js)*stdv(js)*sc; for t=2:H,Y(:,t)=T*Y(:,t-1);end
gp=@(v) Y(ri(v),:)*100;
fprintf('\n=== STAMP-DUTY shock (+1pp stamp-duty rate, eps_stamp) -- the OTC-B channel ===\n');
fprintf('  %-14s %9s %9s %9s %9s %9s\n','var(x100)','Q1','Q4','Q8','Q20','Q40');
for v={'tau_stamp_gap','ph_gap','wealth_gap','ln_C','dln_c','yhat_au'}
  r=ri(v{1}); if isempty(r), fprintf('  %-14s (absent)\n',v{1}); continue; end
  s=Y(r,:)*100; fprintf('  %-14s %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f\n', v{1}, s(1),s(4),s(8),s(20),s(40));
end
fprintf('  CHAIN: +stamp duty -> tau_stamp_gap>0 -> ph_eq down -> ph_gap down -> wealth_gap down -> ln_C down.\n');
% --- monetary bit-identity: eps_i IRF (yhat_au trough) should be UNCHANGED (tau_stamp_gap=0 under eps_i) ---
sci=0.25/stdv(ji); Yi=zeros(n,H); Yi(:,1)=R(:,ji)*stdv(ji)*sci; for t=2:H,Yi(:,t)=T*Yi(:,t-1);end
yh=Yi(ri('yhat_au'),:)*100; ts=Yi(ri('tau_stamp_gap'),:)*100;
fprintf('\n  MONETARY (eps_i 100bp): yhat_au trough %+.5f @Q%d  (committed -0.37083) ; max|tau_stamp_gap|=%.2e (should be 0)\n', min(yh), find(yh==min(yh),1), max(abs(ts)));
