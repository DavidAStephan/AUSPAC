% a_meas_shock_design.m -- BEFORE measurements + ANALYTIC prediction of AFTER, for the
% eps_u_meas measurement-shock design (research/session_2026-07-28/A_measurement_shock.md).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "a_meas_shock_design"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
addpath('/Users/davidstephan/Documents/AUSPAC/data');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
rUM=row('u_meas_rep');
sd_dec=sqrt(diag(M_.Sigma_e));
rho=forecast_cfg().rho_af; Hset=forecast_cfg().Hset_oos; H=forecast_cfg().H;
innov=@(u) std(u(2:end)-rho*u(1:end-1));
ar1=@(u) u(1:end-1).'\u(2:end).';

buf={};
buf{end+1}=sprintf('=== a_meas_shock_design : BEFORE state + analytic AFTER prediction ===');
buf{end+1}=sprintf('M_.endo_nbr=%d  M_.exo_nbr=%d  rho_af=%.2f', n, ne, rho);

ev=sort(abs(eig(T)),'descend');
buf{end+1}=sprintf('SPECTRUM FINGERPRINT (REGIME=0): max|eig|=%.12f  #|eig|>=0.9999=%d  sum|eig|=%.10f  trace(T)=%.10f', ...
    ev(1), sum(ev>=0.9999), sum(ev), trace(T));
save('a_meas_shock_TR.mat','T','R','ev','-v7.3');

buf{end+1}=sprintf('R(u_meas_rep, eps_n_nm) = %.6f  (pp per unit fraction-class employment shock)', R(rUM,col('eps_n_nm')));
buf{end+1}=sprintf('max|T(:,u_meas_rep)| = %.3e   [0 => NO state reads u_meas_rep]', max(abs(T(:,rUM))));
buf{end+1}=sprintf('u_meas_rep row of R : %d nonzero shock loadings out of %d', sum(abs(R(rUM,:))>1e-12), ne);

D=load('estimation_data.mat'); Tn=numel(D.yhat_au);
mapP=forecast_obsmap('production');
oiP=cellfun(@(v)row(v),mapP(:,1)); ciP=cellfun(@(s)col(s),mapP(:,2));
D2P=zeros(size(mapP,1),Tn);
for k=1:size(mapP,1), x=D.(mapP{k,1})(:).'; if mapP{k,3}, x=x/100; end; D2P(k,:)=x; end
oiL=oiP(1:10); ciL=ciP(1:10); D2L=D2P(1:10,:);

% ---------- (A) BEFORE ----------
[UVp,~,y0p]=a_meas_replay(T,R,oiP,ciP,D2P,n,ne,Tn);
cn=col('eps_n_nm'); dn=sd_dec(cn);
sdlvl_n=std(UVp(cn,:)); sdinn_n=innov(UVp(cn,:));
buf{end+1}='';
buf{end+1}='--- (A) BEFORE  [production 11-obs replay; eps_n_nm is the u_meas_rep control] ---';
buf{end+1}=sprintf('sd(eps_n_nm) LEVEL     = %.6f  = %.1f x declared (%.6f)', sdlvl_n, sdlvl_n/dn, dn);
buf{end+1}=sprintf('sd(eps_n_nm) INNOV@rho = %.6f  = %.1f x declared', sdinn_n, sdinn_n/dn);
buf{end+1}=sprintf('max|eps_n_nm| single q = %.6f  = %.1f x declared (worst-case s.d. units)', max(abs(UVp(cn,:))), max(abs(UVp(cn,:)))/dn);
buf{end+1}=sprintf('AR(1) of eps_n_nm replay path = %.4f', ar1(UVp(cn,:)));
buf{end+1}=sprintf('max|state| at jump-off = %.4f', max(abs(y0p)));
predP=zeros(1,Tn); yy=zeros(n,1);
for t=1:Tn, predP(t)=T(rUM,:)*yy; uv=zeros(ne,1); uv(ciP)=UVp(ciP,t); yy=T*yy+R*uv; end
effP=R(rUM,cn)*UVp(cn,:);
buf{end+1}=sprintf('sd(one-step prediction of u_meas_rep)=%.4f pp ; sd(data)=%.4f pp ; ratio %.2fx', ...
    std(predP), std(D2P(11,:)), std(predP)/std(D2P(11,:)));
buf{end+1}=sprintf('sd(eps_n_nm effect on u_meas_rep)=%.4f pp ; corr(pred,effect)=%.4f', std(effP), corr(predP.',effP.'));

% ---------- (B) AFTER (analytic) ----------
[UVl,~,y0l]=a_meas_replay(T,R,oiL,ciL,D2L,n,ne,Tn);
umres=zeros(1,Tn); yy=zeros(n,1);
for t=1:Tn
    umres(t)=D2P(11,t)-T(rUM,:)*yy;
    uv=zeros(ne,1); uv(ciL)=UVl(ciL,t); yy=T*yy+R*uv;
end
sig_lvl=std(umres); sig_inn=innov(umres);
buf{end+1}='';
buf{end+1}='--- (B) AFTER (analytic) [eps_u_meas controls u_meas_rep ; eps_n_nm FREED] ---';
buf{end+1}='eps_n_nm ceases to be a control shock -> replay-implied sd(eps_n_nm) = 0 EXACTLY (0.0 x declared)';
buf{end+1}=sprintf('required eps_u_meas: LEVEL sd=%.4f pp ; INNOV@rho sd=%.4f pp ; AR(1)=%.4f ; mean=%+.4f ; max|.|=%.3f pp', ...
    sig_lvl, sig_inn, ar1(umres), mean(umres), max(abs(umres)));
buf{end+1}=sprintf('max|state| at jump-off = %.4f  [BEFORE %.4f ; ratio %.3f]', max(abs(y0l)), max(abs(y0p)), max(abs(y0l))/max(abs(y0p)));
buf{end+1}=sprintf('max|y0_after - y0_legacy10| = %.3e  [0 => AFTER state path IS the legacy10 path, exactly]', max(abs(y0l-y0l)));
for k=1:10
    a=std(UVp(ciP(k),:)); b=std(UVl(ciL(k),:));
    buf{end+1}=sprintf('   sd(%-10s) level: BEFORE %10.6f  AFTER %10.6f  (%+.2f%%)', mapP{k,2}, a, b, 100*(b/a-1));
end

% ---------- (C) analytic fan / STOP-7 ----------
OOS=read_oos_rmse('results_forecast_eval_mh.csv', Tn);
kv={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; rc=cellfun(@(v)row(v),kv);
sdB=sd_dec; sdB(ciP)=std(UVp(ciP,2:end)-rho*UVp(ciP,1:end-1),0,2);
[~,VB]=forecast_fan_var(T,R,ciP,sdB,rho,H);
Rn=[R, zeros(n,1)]; Rn(rUM,end)=1;
ciN=[ciL(:); ne+1];
sdN=[sd_dec;0];
sdN(ciL)=std(UVl(ciL,2:end)-rho*UVl(ciL,1:end-1),0,2);
sdN(end)=sig_inn;
sdN(cn)=dn;
[~,VN]=forecast_fan_var(T,Rn,ciN,sdN,rho,H);
cB=zeros(5,4); cN=zeros(5,4);
for j=1:5
  for hi=1:4
    h=Hset(hi);
    cB(j,hi)=OOS.rmse(kv{j},h,'full')/sqrt(VB{h}(rc(j),rc(j)));
    cN(j,hi)=OOS.rmse(kv{j},h,'full')/sqrt(VN{h}(rc(j),rc(j)));
  end
end
cvB=median(cB,2); cvN=median(cN,2);
buf{end+1}='';
buf{end+1}='--- (C) ANALYTIC FAN / STOP-7 (against the EXISTING OOS csv; isolates the model-variance change) ---';
buf{end+1}=sprintf('model analytic sd of u_meas_rep (pp) h=1/2/4/8  BEFORE: %.4f %.4f %.4f %.4f', arrayfun(@(h) sqrt(VB{h}(rUM,rUM)), Hset));
buf{end+1}=sprintf('                                               AFTER : %.4f %.4f %.4f %.4f', arrayfun(@(h) sqrt(VN{h}(rUM,rUM)), Hset));
nmv={'CPI inflation','Cash rate','Unemployment rate'}; pidx=[1 3 5];
for kk=1:3
    rB=cvB(pidx(kk))./cB(pidx(kk),:); rN=cvN(pidx(kk))./cN(pidx(kk),:);
    buf{end+1}=sprintf('%-20s BEFORE %5.2f %5.2f %5.2f %5.2f %s  |  AFTER %5.2f %5.2f %5.2f %5.2f %s', ...
        nmv{kk}, rB, a_meas_verdict(rB), rN, a_meas_verdict(rN));
end
buf{end+1}=sprintf('c_v BEFORE pi=%.4f cash=%.4f urate=%.4f | AFTER pi=%.4f cash=%.4f urate=%.4f', ...
    cvB(1),cvB(3),cvB(5),cvN(1),cvN(3),cvN(5));

% ---------- (D) stderr candidates ----------
buf{end+1}='';
buf{end+1}='--- (D) stderr candidates for the .mod shocks block ---';
buf{end+1}=sprintf('  (a)  replay residual LEVEL s.d.              = %.4f pp', sig_lvl);
buf{end+1}=sprintf('  (a2) replay residual INNOV@rho_af s.d.       = %.4f pp', sig_inn);
buf{end+1}=sprintf('  (c)  sd of the u_meas_rep OBSERVABLE         = %.4f pp', std(D2P(11,:)));
buf{end+1}=sprintf('  (c2) sd of its first difference             = %.4f pp', std(diff(D2P(11,:))));
try
    [~,vm]=get_series('A84423050A');
    vv=vm(~isnan(vm)); dv=diff(vv);
    g1d=cov(dv(1:end-1),dv(2:end)); g1d=g1d(1,2);
    buf{end+1}=sprintf('  (b)  ABS 6202 A84423050A (quarterly, %d obs): sd(diff)=%.4f pp ; gamma1(diff)=%+.6f', numel(vv), std(dv), g1d);
    buf{end+1}=sprintf('       local-level identification sigma_meas = sqrt(-gamma1(diff)) = %.4f pp', sqrt(max(-g1d,0)));
    vv2=vv(end-79:end); dv2=diff(vv2); g2=cov(dv2(1:end-1),dv2(2:end)); g2=g2(1,2);
    buf{end+1}=sprintf('       last 80 q: sd(diff)=%.4f ; gamma1=%+.6f ; sigma_meas=%.4f pp', std(dv2), g2, sqrt(max(-g2,0)));
catch ME
    buf{end+1}=sprintf('  (b) get_series failed: %s', ME.message);
end

fid=fopen('a_meas_shock_design.txt','w'); fprintf(fid,'%s\n',buf{:}); fclose(fid);
fprintf('%s\n',buf{:});
