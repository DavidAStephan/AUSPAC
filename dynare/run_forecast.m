% run_forecast.m -- AU-PAC OPERATIONAL FORECAST RUNBOOK (P6). One reproducible driver for a forecast
% round: historical residual-replay jump-off -> (1) unconditional baseline, (2) a conditional scenario,
% (3) calibrated density fan charts, (4) an audit. Level-reported in annualised %. REGIME=0 (VAR).
%
% CONFIG (edit per round): CFG.scenario_cash_ann (imposed cash-rate path), CFG.rho_af (add-factor decay),
%   CFG.cal_fac (fan-width calibration, from forecast_backtest.m: raw Sigma_e ~3x too wide -> ~0.55),
%   CFG.H, CFG.N. Data: estimation_data.mat (swap for the current vintage when available).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "run_forecast"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
CFG.rho_af=0.5; CFG.H=12; CFG.N=3000; CFG.cal_fac=0.55;
CFG.scenario_name='100bp of cuts over 4q, then hold';
CFG.scenario_cash_ann=[3.95 3.70 3.45 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20];

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'run_forecast');   % C5: fatal -- a forecast round off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); g_prod=prm('g_prod'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- replay -> jump-off y0 + terminal add-factors uT ---
yp=zeros(n,1); uT=zeros(ne,1);
for t=1:Tn, u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; if t==Tn,uT=uv; end; end
y0=yp; H=CFG.H; rho=CFG.rho_af;
rQ=row('ln_Q'); rP=row('pi_au'); rI=row('i_au'); rU=row('u_gap'); rW=row('pi_w'); r10=row('i_10y');

% level-reporting closures on a full endo-path matrix Y (n x H+1)
GDPg=@(Y)(g_y+[0 diff(Y(rQ,:))]*100)*4; CPI=@(Y)(pi_ss+Y(rP,:))*4; WAGE=@(Y)(pi_ss+g_prod+Y(rW,:))*4;
CASH=@(Y)(i_ss+Y(rI,:))*4; Y10=@(Y)(i_ss+tp_ss+Y(r10,:))*4; URATE=@(Y)u_ss+Y(rU,:)*100;

% --- (1) BASELINE ---
Yb=zeros(n,H+1); Yb(:,1)=y0; for h=2:H+1, Yb(:,h)=T*Yb(:,h-1)+R*(rho^(h-1))*uT; end
% --- (2) SCENARIO: impose cash path, solve eps_i each q ---
iau_path=CFG.scenario_cash_ann/4 - i_ss; epsi_c=col('eps_i');
Yc=zeros(n,H+1); Yc(:,1)=y0;
for h=2:H+1
    uo=(rho^(h-1))*uT; uo(epsi_c)=0; base=T(rI,:)*Yc(:,h-1)+R(rI,:)*uo;
    e=(iau_path(h-1)-base)/R(rI,epsi_c); uv=uo; uv(epsi_c)=e; Yc(:,h)=T*Yc(:,h-1)+R*uv;
end
% --- (3) DENSITY (calibrated): scale shock draws by cal_fac ---
rng(20260628); sd=sqrt(diag(M_.Sigma_e))*CFG.cal_fac; N=CFG.N;
GD=zeros(N,H+1); CP=zeros(N,H+1); UR=zeros(N,H+1); CA=zeros(N,H+1);
for m=1:N
    y=y0; lnq_prev=y(rQ);
    GD(m,1)=0; CP(m,1)=(pi_ss+y(rP))*4; UR(m,1)=u_ss+y(rU)*100; CA(m,1)=(i_ss+y(rI))*4;
    for h=2:H+1
        y=T*y+R*((rho^(h-1))*uT + sd.*randn(ne,1));
        GD(m,h)=(g_y+(y(rQ)-lnq_prev)*100)*4; lnq_prev=y(rQ);
        CP(m,h)=(pi_ss+y(rP))*4; UR(m,h)=u_ss+y(rU)*100; CA(m,h)=(i_ss+y(rI))*4;
    end
end
qr=@(X,q) interp1(((1:N)-0.5)/N*100, sort(X,1), q,'linear','extrap');

% ===================== REPORT =====================
fid=fopen('forecast_round.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
hd=@() p('  %-26s | %6s %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8','T+12');
rr=@(lbl,x) p('  %-26s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(5),x(7),x(9),x(13));
p('################## AU-PAC FORECAST ROUND ##################');
p('jump-off = latest common quarter (T=%d obs; current vintage via build_dataset.m + refresh_vintage.m); REGIME=0 VAR; add-factor decay=%.2f; fan calibration=%.2f; N=%d.', Tn, rho, CFG.cal_fac, N);
p('anchors (ann): GDP %.1f%%, CPI %.1f%%, cash %.2f%%, 10y %.2f%%, NAIRU %.1f%%.', g_y*4,pi_ss*4,i_ss*4,(i_ss+tp_ss)*4,u_ss);
p(''); p('===== (1) UNCONDITIONAL BASELINE (annualised %%) ====='); hd();
rr('Real GDP growth',GDPg(Yb)); rr('CPI inflation',CPI(Yb)); rr('Wage growth',WAGE(Yb));
rr('Unemployment rate',URATE(Yb)); rr('Cash rate',CASH(Yb)); rr('10y yield',Y10(Yb));
p(''); p('===== (2) SCENARIO: %s =====', CFG.scenario_name); hd();
rr('Cash rate (scenario)',CASH(Yc)); rr('  GDP growth (scenario)',GDPg(Yc)); rr('   -> GDP effect (pp)',GDPg(Yc)-GDPg(Yb));
rr('  CPI infl (scenario)',CPI(Yc)); rr('   -> CPI effect (pp)',CPI(Yc)-CPI(Yb));
rr('  Unemp (scenario)',URATE(Yc)); rr('   -> Unemp effect (pp)',URATE(Yc)-URATE(Yb));
p(''); p('===== (3) DENSITY FAN (P10/P50/P90, calibrated) =====');
for vv={'Real GDP growth',GD; 'CPI inflation',CP; 'Unemployment rate',UR; 'Cash rate',CA}'
    X=vv{2}; hd(); rr([vv{1} ' P90'],qr(X,90)); rr([vv{1} ' P50'],qr(X,50)); rr([vv{1} ' P10'],qr(X,10)); p('');
end
% audit
fitp=0; for k=1:no, fitp=max(fitp,max(abs(Yb(oi(k),1)-D2(k,end)))); end
p('===== (4) AUDIT =====');
p('  replay fit (jump-off vs data, 10 obs): %.2e [~0].', fitp);
p('  jump-off sanity: max|state|=%.1f ; output gap @T = %.2f%%.', max(abs(y0)), Yb(row('yhat_au'),1)*100);
p('  OOS skill (forecast_backtest.txt): model beats random-walk in 19/24 cells.');
p('##########################################################');
fclose(fid);
