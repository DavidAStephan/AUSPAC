% a_meas_stop7.m -- reproduces run_forecast.m's fan-calibration / STOP-7 block EXACTLY
% (analytic path only: replay -> sd_af -> forecast_fan_var -> cells -> c_v -> ratios), so the
% STOP-7 verdict can be read even though run_forecast.m aborts earlier at the pre-existing STOP-8.
% Also reports the URATE baseline path and the raw GDP-growth width used by STOP-8.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "a_meas_stop7"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss');
CFGF=forecast_cfg(); rho=CFGF.rho_af; H=CFGF.H; Hset=CFGF.Hset_oos;

map=forecast_obsmap('production'); no=size(map,1);
oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2));
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
[UV,~,y0]=a_meas_replay(T,R,oi,ci,D2,n,ne,Tn); uT=UV(:,end);

rQ=row('ln_Q'); rP=row('pi_au'); rI=row('i_au'); rUM=row('u_meas_rep');
NB=load('nairu_bar.mat'); ME=load('estimation_meta.mat');
d_end=ME.meta.sample_start+calquarters(Tn-1);
k_nb=find(year(NB.ud)==year(d_end)&quarter(NB.ud)==quarter(d_end),1);
nb=repmat(NB.nairu_bar(k_nb),1,H+1);
Yb=zeros(n,H+1); Yb(:,1)=y0; for h=2:H+1, Yb(:,h)=T*Yb(:,h-1)+R*(rho^(h-1))*uT; end

sd_af=forecast_shock_scale('replay_af',UV,ci,M_);
[~,V]=forecast_fan_var(T,R,ci,sd_af,rho,H);
OOS=read_oos_rmse('results_forecast_eval_mh.csv',Tn);
kv={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; rc=cellfun(@(v)row(v),kv);
cells=zeros(5,4);
for j=1:5
  for hi=1:4
    h=Hset(hi);
    cells(j,hi)=OOS.rmse(kv{j},h,'full')/sqrt(V{h}(rc(j),rc(j)));
  end
end
c_v=median(cells,2);

b={};
b{end+1}='=== a_meas_stop7 : post-fix fan calibration / STOP-7 (mirrors run_forecast.m) ===';
b{end+1}=sprintf('M_.exo_nbr=%d ; controlled shock for u_meas_rep = %s', ne, map{end,2});
b{end+1}=sprintf('replay fit residual = %.3e ; max|state| = %.4f', max(abs(y0(oi)-D2(:,end))), max(abs(y0)));
b{end+1}='';
b{end+1}='--- controlled-shock scale table (as printed by run_forecast 3b) ---';
b{end+1}=sprintf('  %-12s %9s %10s %13s %10s %8s','shock','declared','sd(level)','sd(innov@rho)','innov/decl','AR(1)');
sd_dec=sqrt(diag(M_.Sigma_e));
for k=1:no
    u=UV(ci(k),:); lv=std(u); iv=std(u(2:end)-rho*u(1:end-1)); a1=u(1:end-1).'\u(2:end).';
    b{end+1}=sprintf('  %-12s %9.6f %10.4f %13.4f %9.1fx %8.3f', map{k,2}, sd_dec(ci(k)), lv, iv, iv/sd_dec(ci(k)), a1);
end
cn=col('eps_n_nm');
b{end+1}=sprintf('  %-12s %9.6f %10.4f %13.4f %9.1fx  (FREED: no longer controlled)', ...
    'eps_n_nm', sd_dec(cn), std(UV(cn,:)), std(UV(cn,2:end)-rho*UV(cn,1:end-1)), ...
    std(UV(cn,2:end)-rho*UV(cn,1:end-1))/sd_dec(cn));
b{end+1}='';
b{end+1}='--- STOP-7 ---';
b{end+1}=sprintf('c_v: pi=%.4f yhat=%.4f cash=%.4f dln_c=%.4f urate=%.4f', c_v);
b{end+1}=sprintf('analytic sd u_meas_rep (pp) h=1/2/4/8 : %.4f %.4f %.4f %.4f', arrayfun(@(h) sqrt(V{h}(rUM,rUM)),Hset));
b{end+1}=sprintf('OOS RMSE u_meas_rep (pp) h=1/2/4/8    : %.4f %.4f %.4f %.4f', arrayfun(@(h) OOS.rmse('u_meas_rep',h,'full'),Hset));
nmv={'CPI inflation','Cash rate','Unemployment rate'}; pidx=[1 3 5]; nf=0;
for kk=1:3
    r=c_v(pidx(kk))./cells(pidx(kk),:); v=a_meas_verdict(r); nf=nf+strcmp(v,'FAIL');
    b{end+1}=sprintf('  %-20s %5.2f %5.2f %5.2f %5.2f  %s', nmv{kk}, r, v);
end
b{end+1}=sprintf('STOP-7 n_fail = %d  (assert requires < 2 ; URATE fan published only if URATE PASSes)', nf);
b{end+1}='';
b{end+1}='--- baseline paths (deterministic, unaffected by the fan) ---';
b{end+1}=sprintf('URATE baseline (pp) h=0..12: %s', sprintf('%.2f ', nb+Yb(rUM,:)));
b{end+1}=sprintf('GDP growth baseline (ann %%): %s', sprintf('%.2f ', (g_y+[0 diff(Yb(rQ,:))]*100)*4));
b{end+1}=sprintf('CPI baseline (ann %%)       : %s', sprintf('%.2f ', (pi_ss+Yb(rP,:))*4));
b{end+1}=sprintf('Cash baseline (ann %%)      : %s', sprintf('%.2f ', (i_ss+Yb(rI,:))*4));
fid=fopen('a_meas_stop7.txt','w'); fprintf(fid,'%s\n',b{:}); fclose(fid);
fprintf('%s\n',b{:});
