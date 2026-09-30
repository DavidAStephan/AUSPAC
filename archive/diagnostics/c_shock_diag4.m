% c_shock_diag4.m -- SHOCK-SCALE DIAGNOSTIC, pass 4: the near-unit-root replay residual.
% (i) innovation scale sd(diff) vs declared vs level-sd; (ii) the fan on an innovation basis;
% (iii) rho_af consistency with the measured residual persistence.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
fid=fopen('diagnostics/c_shock_diag4.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
sd_dec=sqrt(diag(M_.Sigma_e));
map=forecast_obsmap('production'); no=size(map,1);
oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
uT=UV(:,Tn); y0=YP(:,Tn);

p('=== A. THE CORRECT INNOVATION SCALE: sd(level) vs sd(first difference) vs declared ===');
p('  %-12s %11s %11s %11s %9s %9s %9s %9s', 'shock','declared','sd(level)','sd(diff)','lvl/dec','dif/dec','AR(1)','DFGLS-ish');
sd_inn = sd_dec;
for k=1:numel(ci)
    kk=ci(k); u=UV(kk,:).'; du=diff(u);
    r1=u(1:end-1)\u(2:end);
    % simple ADF t-stat on Delta u = a*u(-1) + e (no const, no trend)
    x=u(1:end-1); yv=du; a=x\yv; res=yv-x*a; se=sqrt(sum(res.^2)/(numel(yv)-1)/sum(x.^2)); tstat=a/se;
    sd_inn(kk)=std(du);
    p('  %-12s %11.6f %11.4f %11.4f %8.1fx %8.1fx %9.3f %9.2f', M_.exo_names{kk}, sd_dec(kk), std(u), std(du), ...
      std(u)/sd_dec(kk), std(du)/sd_dec(kk), r1, tstat);
end
p('  (ADF-ish t on Delta u = a*u(-1): 5%% no-constant critical value ~ -1.95. t > -1.95 => cannot reject a UNIT ROOT');
p('   in the replay residual, i.e. its LEVEL sd is a window-length artefact, not an innovation scale.)');

p('');
p('=== B. the fan on three bases (analytic, c=0.8186; widths = 2*1.2816*c*sd) ===');
IRFm=zeros(n,12,ne); for k=1:ne, x=zeros(n,1); for s=1:12, x=T*x+(s==1)*R(:,k); IRFm(:,s,k)=x; end, end
rQ=row('ln_Q'); rUM=row('u_meas_rep'); rP=row('pi_au'); rI=row('i_au');
sd_lvl=sd_dec; sd_lvl(ci)=std(UV(ci,:),0,2);
bases={'declared (.mod)',sd_dec; 'replay LEVEL sd (published)',sd_lvl; 'replay INNOVATION sd (diff)',sd_inn};
OOS=read_oos_rmse('forecast/results_forecast_eval_mh.csv',Tn);
for h=[1 4 8]
  p('  --- T+%d ---', h);
  for bb=1:3
    sd=bases{bb,2}; Vg=0; Vu=0; Vp=0; Vi=0;
    for k=1:ne
      q=squeeze(IRFm(rQ,1:h,k)); q0=[0 q(1:end-1)];
      Vg=Vg+sd(k)^2*sum((400*(q-q0)).^2);
      Vu=Vu+sd(k)^2*sum(squeeze(IRFm(rUM,1:h,k)).^2);
      Vp=Vp+sd(k)^2*sum((4*squeeze(IRFm(rP,1:h,k))).^2);
      Vi=Vi+sd(k)^2*sum((4*squeeze(IRFm(rI,1:h,k))).^2);
    end
    p('    %-30s GDPg %7.2f  URATE %7.2f  CPI %7.2f  CASH %7.2f', bases{bb,1}, ...
      2*1.2816*0.8186*sqrt(Vg), 2*1.2816*0.8186*sqrt(Vu), 2*1.2816*0.8186*sqrt(Vp), 2*1.2816*0.8186*sqrt(Vi));
  end
  p('    %-30s              URATE %7.2f  CPI %7.2f  CASH %7.2f', 'OOS yardstick (2*1.2816*RMSE)', ...
    2*1.2816*OOS.rmse('u_meas_rep',h,'full'), 2*1.2816*4*OOS.rmse('pi_au',h,'full'), 2*1.2816*4*OOS.rmse('i_au',h,'full'));
end

p('');
p('=== C. rho_af consistency: the residual is ~RW, so rho_af=0.5 is internally inconsistent ===');
H=12; HZ=[2 3 5 7 9 13]; nb=4.1920;
g_y=prm('g_y'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); pi_ss=prm('pi_ss_au'); g_prod=prm('g_prod');
r10=row('i_10y'); rW=row('pi_w');
p('  measured AR(1) of the 5 flagged replay residuals: see A (0.925-1.002).');
p('  %-10s %s', 'rho_af', sprintf('%8s','GDPg T+1','URATEmin','10y max','pi_w min','cash max'));
for ra=[0 0.25 0.5 0.75 0.9 0.95 1.0]
    Y=zeros(n,H+1); Y(:,1)=y0; for h=2:H+1, Y(:,h)=T*Y(:,h-1)+R*(ra^(h-1))*uT; end
    gd=(g_y+[0 diff(Y(rQ,:))]*100)*4; ur=nb+Y(rUM,:); y10=(i_ss+tp_ss+Y(r10,:))*4;
    pw=(pi_ss+g_prod+Y(rW,:))*4; ca=(i_ss+Y(rI,:))*4;
    p('  %-10.2f %8.2f %8.2f %8.2f %8.2f %8.2f', ra, gd(2), min(ur(HZ)), max(y10(HZ)), min(pw(HZ)), max(ca(HZ)));
end
p('  full baseline table at rho_af=1.0:');
Y=zeros(n,H+1); Y(:,1)=y0; for h=2:H+1, Y(:,h)=T*Y(:,h-1)+R*uT; end
lab={'Real GDP growth','CPI inflation','Wage growth','Unemployment rate','Cash rate','10y yield'};
V=[ (g_y+[0 diff(Y(rQ,:))]*100)*4 ; (pi_ss+Y(rP,:))*4 ; (pi_ss+g_prod+Y(rW,:))*4 ; nb+Y(rUM,:) ; (i_ss+Y(rI,:))*4 ; (i_ss+tp_ss+Y(r10,:))*4 ];
for j=1:6, p('    %-22s %s', lab{j}, sprintf('%8.2f', V(j,HZ))); end

fclose(fid); disp('c_shock_diag4 DONE');
