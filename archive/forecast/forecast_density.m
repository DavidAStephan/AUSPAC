% forecast_density.m -- FORECASTING P3: stochastic / density (fan-chart) forecast.
% From the consistent residual-replay jump-off, Monte-Carlo N paths by drawing shocks ~ N(0,Sigma_e)
% around the add-factor-decay central path, then report percentile fans for the headline series.
% (Gaussian Sigma_e widths are ~roughly calibrated -- moment ratios 0.6-4x, check_moments_report.txt --
%  so the bands are indicative pending the P4 backtest calibration / a bootstrapped-shock variant.)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); u_ss=prm('u_star_ss');

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
yprev=zeros(n,1); uT=zeros(ne,1);
for t=1:Tn, u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u; yprev=T*yprev+R*uvec; if t==Tn,uT=uvec; end; end
y0=yprev; CFGF=forecast_cfg(); rho_af=CFGF.rho_af; H=CFGF.H;   % single-sourced (D fix)

% --- Monte-Carlo ---
rng(20260628); N=3000; sd=sqrt(diag(M_.Sigma_e));
rQ=row('ln_Q'); rP=row('pi_au'); rI=row('i_au'); rU=row('u_gap');
LNQ=zeros(N,H+1); PIA=zeros(N,H+1); IAU=zeros(N,H+1); UG=zeros(N,H+1);
for m=1:N
    y=y0; LNQ(m,1)=y(rQ); PIA(m,1)=y(rP); IAU(m,1)=y(rI); UG(m,1)=y(rU);
    for h=2:H+1
        y=T*y + R*((rho_af^(h-1))*uT + sd.*randn(ne,1));
        LNQ(m,h)=y(rQ); PIA(m,h)=y(rP); IAU(m,h)=y(rI); UG(m,h)=y(rU);
    end
end
GDPg=(g_y+[zeros(N,1) diff(LNQ,1,2)]*100)*4; CPIf=(pi_ss+PIA)*4; CASHf=(i_ss+IAU)*4; URf=u_ss+UG*100;

% percentile across paths (sort + interpolate; no toolbox dependency)
qrow=@(X,q) interp1(((1:N)-0.5)/N*100, sort(X,1), q, 'linear','extrap');

fid=fopen('forecast/forecast_density.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('=========== AU-PAC DENSITY (FAN-CHART) FORECAST -- N=%d draws ===========', N);
p('Gaussian Sigma_e draws around the baseline; percentiles P10/P50/P90 (annualised %%).');
fan=@(name,X) deal(qrow(X,10),qrow(X,50),qrow(X,90),name);
hdr=@() p('  %-22s | %6s %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8','T+12');
showrow=@(lbl,v) p('  %-22s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, v(2),v(3),v(5),v(7),v(9),v(13));
vars={'Real GDP growth',GDPg; 'CPI inflation',CPIf; 'Unemployment rate',URf; 'Cash rate',CASHf};
for k=1:size(vars,1)
    X=vars{k,2}; lo=qrow(X,10); md=qrow(X,50); hi=qrow(X,90);
    p(''); hdr();
    showrow([vars{k,1} '  P90'], hi);
    showrow([vars{k,1} '  P50'], md);
    showrow([vars{k,1} '  P10'], lo);
    showrow('  90-10 width', hi-lo);
end
p('');
p('READ: P50 ~= the baseline central path; the P10-P90 band is the forecast uncertainty (1-std-ish).');
p('Bands are Gaussian-Sigma_e (indicative); P4 backtest calibrates widths / a bootstrapped-shock variant');
p('respects fat tails. This completes the THIRD mode: unconditional + conditional + STOCHASTIC.');
p('======================================================================');
fclose(fid);
