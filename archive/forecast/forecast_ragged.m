% forecast_ragged.m -- CURRENT-VINTAGE forecasting with RAGGED-EDGE data.
% Real-time data arrive on different schedules: here the E-SAT cores / 10y / trend run to 2024Q4 but the
% ABS national-accounts series (consumption au_consumption, non-dwelling investment au_gfcf_nondwelling ->
% dln_c, dln_ib) end 2023Q3. Instead of truncating to the common sample (the prepare_estimation_data.m
% behaviour, which pins the jump-off at 2023Q3), we replay the ragged panel: at each quarter control ONLY
% the observables that are present, and let the model impute the missing ones. This advances the jump-off
% to the latest available quarter (2024Q4) using existing data, and makes the harness vintage-robust.
% (To reach 2026Q1 = "today", extend the raw series; see forecast_ragged.txt for the recipe.)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; ROOT='/Users/davidstephan/Documents/AUSPAC'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

% --- build the 10 observables to 2024Q4 with NaNs preserved (mirror prepare_estimation_data.m transforms) ---
Tb=readtable(fullfile(ROOT,'dataset.csv')); Te=readtable(fullfile(ROOT,'data','extended_dataset.csv'));
dts=datetime(Tb.date,'InputFormat','yyyy-MM-dd'); Nq=height(Tb);
RAW=[ Tb.au_ygap, Tb.au_pi, Tb.au_irate/4, Tb.us_ygap, Tb.us_pi, Te.au_pi_w, ...
      [NaN;diff(log(Te.au_consumption))]*100, [NaN;diff(log(Te.au_gfcf_nondwelling))]*100, ...
      Te.au_i10/4, nan(Nq,1) ];                     % dy_bar_gap left NaN (trend obj) -> drop from control set
names={'yhat_au','pi_au','i_au','yhat_us','pi_us','pi_w','dln_c','dln_ib','i_10y','dy_bar_gap'};
fracm=[1 0 0 1 0 0 1 1 0 1];                          % fraction-class -> /100 to model units
% demean by the common-sample mean (rows where the first 9 are all present), to match the estimation build
common = all(~isnan(RAW(:,1:9)),2);
mu = mean(RAW(common,:),1,'omitnan');
OBS = (RAW - mu);                                     % demeaned, NaNs preserved
for k=1:10, if fracm(k), OBS(:,k)=OBS(:,k)/100; end; end   % model units

% --- control map (drop dy_bar_gap: its raw obj is not in this panel) ---
map={'yhat_au','eps_q';'pi_au','eps_pi';'i_au','eps_i';'yhat_us','eps_q_us';'pi_us','eps_pi_us'; ...
     'pi_w','eps_w';'dln_c','eps_c';'dln_ib','eps_ib_nm';'i_10y','eps_10y'};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2));
okeep=1:no;                                           % observable columns in OBS for these 9

% --- ragged-edge replay: control the present observables each quarter ---
yp=zeros(n,1); uT=zeros(ne,1); lastq=1; nctrl=zeros(Nq,1);
for t=1:Nq
    av = find(~isnan(OBS(t,okeep)));                  % available observables this quarter
    if isempty(av), continue; end
    Bt=R(oi(av),ci(av)); rhs=OBS(t,okeep(av)).' - T(oi(av),:)*yp;
    u=Bt\rhs; uv=zeros(ne,1); uv(ci(av))=u;
    yp=T*yp+R*uv; uT=uv; lastq=t; nctrl(t)=numel(av);
end
y0=yp;
fid=fopen('forecast/forecast_ragged.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('============ CURRENT-VINTAGE (RAGGED-EDGE) FORECAST ============');
p('panel to %s; jump-off = %s; controlled obs/quarter: full=%d, ragged tail=%d.', ...
   datestr(dts(end),'yyyyQQ'), datestr(dts(lastq),'yyyyQQ'), max(nctrl), min(nctrl(nctrl>0)));
p('ragged tail (national accounts dln_c/dln_ib end %s; rest to %s):', datestr(dts(find(~isnan(OBS(:,7)),1,'last')),'yyyyQQ'), datestr(dts(end),'yyyyQQ'));
for t=find(nctrl>0 & nctrl<no)'
    miss=names(okeep(isnan(OBS(t,okeep)))); p('   %s: controlled %d/9 (model-imputed: %s)', datestr(dts(t),'yyyyQQ'), nctrl(t), strjoin(miss,','));
end
p('  jump-off sanity: max|state|=%.1f (bounded => on-manifold).', max(abs(y0)));

% --- forecast (add-factor decay) + level report ---
rho=forecast_cfg().rho_af; H=12; Yf=zeros(n,H+1); Yf(:,1)=y0; for h=2:H+1, Yf(:,h)=T*Yf(:,h-1)+R*(rho^(h-1))*uT; end   % single-sourced (D fix)
GDPg=(g_y+[0 diff(Yf(row('ln_Q'),:))]*100)*4; CPI=(pi_ss+Yf(row('pi_au'),:))*4;
CASH=(i_ss+Yf(row('i_au'),:))*4; URATE=u_ss+Yf(row('u_gap'),:)*100; Y10=(i_ss+tp_ss+Yf(row('i_10y'),:))*4;
p(''); p('FORECAST from %s (annualised %%):', datestr(dts(lastq),'yyyyQQ'));
p('  %-18s | %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8');
rr=@(l,x) p('  %-18s | %6.2f %6.2f %6.2f %6.2f %6.2f', l, x(2),x(3),x(5),x(7),x(9));
rr('Real GDP growth',GDPg); rr('CPI inflation',CPI); rr('Unemployment rate',URATE); rr('Cash rate',CASH); rr('10y yield',Y10);
p('');
p('DATA RECIPE to reach 2026Q1 ("today"): extend, in data/, to 2026Q1 then re-run prepare_estimation_data.m:');
p('  dataset.csv          : au_ygap,au_pi,au_irate (RBA/ABS), us_ygap,us_pi (FRED)   [currently ->2024Q4]');
p('  extended_dataset.csv : au_consumption,au_gfcf_nondwelling (ABS 5206), au_pi_w (ABS 6345 WPI), au_i10 (RBA F2)  [na series ->2023Q3]');
p('  trend_series.mat     : re-run compute_trend_objects.m after extending the supply data');
p('===============================================================');
fclose(fid);
