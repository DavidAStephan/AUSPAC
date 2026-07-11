% forecast_currentvintage.m -- CURRENT-VINTAGE (2026Q1) forecast from self-pulled authoritative data.
% Pulled 2026-06-28 from RBA statistical tables (public CSVs) + ABS-via-RBA:
%   real GDP (H1, GGDPCVGDP), cash rate (F1.1, FIRMMCRT), 10y yield (F2.1), CPI q/q (G1).
% AU OUTPUT GAP via the HAMILTON (2018) filter on real GDP, spliced to the existing E-SAT gap at 2024Q4.
% NOT reliably fetchable -> model-imputed via the ragged-edge replay (flagged): US block (us_ygap, us_pi),
% national accounts (dln_c, dln_ib), wages (pi_w). FRED (US) blocked 403; ABS 5206 components not pulled.
% INDICATIVE ONLY: replace with the official ABS/RBA vintage + the model's own gap construction before use.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; ROOT='/Users/davidstephan/Documents/AUSPAC'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'forecast_currentvintage');   % C5: fatal -- a forecast off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

% --- existing RAW panel to 2024Q4 (mirror prepare_estimation_data transforms) ---
Tb=readtable(fullfile(ROOT,'dataset.csv')); Te=readtable(fullfile(ROOT,'data','extended_dataset.csv'));
RAW=[ Tb.au_ygap, Tb.au_pi, Tb.au_irate/4, Tb.us_ygap, Tb.us_pi, Te.au_pi_w, ...
      [NaN;diff(log(Te.au_consumption))]*100, [NaN;diff(log(Te.au_gfcf_nondwelling))]*100, Te.au_i10/4, nan(height(Tb),1) ];
names={'yhat_au','pi_au','i_au','yhat_us','pi_us','pi_w','dln_c','dln_ib','i_10y','dy_bar_gap'};

% --- Hamilton (2018) gap on authoritative real GDP (H1) ---
lines=strsplit(fileread(fullfile(ROOT,'data','rba_h1_gdp_2026q1.csv')),'\n'); gd=[]; gv=[];
for i=1:numel(lines)
    tok=regexp(strtrim(lines{i}),'^(\d{2})/(\d{2})/(\d{4}),([0-9]+)','tokens','once');
    if ~isempty(tok), gd(end+1,1)=str2double(tok{3})*4+ceil(str2double(tok{2})/3); gv(end+1,1)=str2double(tok{4}); end
end
y=100*log(gv); H=zeros(size(y))*NaN;                    % Hamilton: y_t on [1 y_{t-8..t-11}], resid = gap
X=[ones(numel(y),1) [nan(8,1);y(1:end-8)] [nan(9,1);y(1:end-9)] [nan(10,1);y(1:end-10)] [nan(11,1);y(1:end-11)]];
ok=all(~isnan([y X]),2); b=X(ok,:)\y(ok); H(ok)=y(ok)-X(ok,:)*b;   % gap (%) over the full GDP sample
gq=@(yr,q) H(gd==yr*4+q);                                % gap at year yr quarter q
ham24Q4=gq(2024,4);

% --- new quarters 2025Q1..2026Q1: authoritative AU data (pulled 2026-06-28) ---
% cash rate target quarterly avg (F1.1, annual %): 2025 4.233/3.987/3.717/3.600 ; 2026Q1 3.797
cashA=[4.233 3.987 3.717 3.600 3.797];   % au_irate = /4 (quarterly)
i10A =[4.442 4.275 4.288 4.456 4.811];   % 10y quarterly avg (annual %); au_i10 = /4
cpiA =[0.90  0.70  1.20  0.80  1.20 ];   % CPI q/q % (headline; FLAG: may be SA vs the original au_pi)
gapA =[gq(2025,1) gq(2025,2) gq(2025,3) gq(2025,4) gq(2026,1)];  % Hamilton gaps
ay24 = RAW(end,1);                       % existing au_ygap @2024Q4 (splice anchor)
NEW=nan(5,10);
NEW(:,1)= ay24 + (gapA(:)-ham24Q4);      % au_ygap: Hamilton change spliced onto the existing gap
NEW(:,2)= cpiA(:);                       % au_pi
NEW(:,3)= cashA(:)/16;                   % i_au raw: existing col3 = au_irate/4 = (cash/4)/4 = cash/16; match it
                                         % (the pipeline's extra /4 means i_au is on a cash/16 scale -> the
NEW(:,9)= i10A(:)/4;                     % i_10y raw (au_i10/4)
% cols 4,5 (US), 6 (wages), 7,8 (NA): left NaN -> ragged-edge imputed
RAW=[RAW; NEW];

% --- demean by common-sample mean (rows with first 9 present), then to model units ---
common=all(~isnan(RAW(:,1:9)),2); mu=mean(RAW(common,:),1,'omitnan');
OBS=RAW-mu; fr=[1 0 0 1 0 0 1 1 0 1]; for k=1:10, if fr(k), OBS(:,k)=OBS(:,k)/100; end; end
Nq=size(OBS,1);

% --- ragged-edge replay -> jump-off 2026Q1 ---
map={'yhat_au','eps_q';'pi_au','eps_pi';'i_au','eps_i';'yhat_us','eps_q_us';'pi_us','eps_pi_us'; ...
     'pi_w','eps_w';'dln_c','eps_c';'dln_ib','eps_ib_nm';'i_10y','eps_10y'};
oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); ok9=1:9;
yp=zeros(n,1); uT=zeros(ne,1);
for t=1:Nq
    av=find(~isnan(OBS(t,ok9))); if isempty(av), continue; end
    u=R(oi(av),ci(av))\(OBS(t,ok9(av)).'-T(oi(av),:)*yp); uv=zeros(ne,1); uv(ci(av))=u; yp=T*yp+R*uv; uT=uv;
end
y0=yp;
% --- forecast + level report ---
rho=0.5; Hh=12; Yf=zeros(n,Hh+1); Yf(:,1)=y0; for h=2:Hh+1, Yf(:,h)=T*Yf(:,h-1)+R*(rho^(h-1))*uT; end
GDPg=(g_y+[0 diff(Yf(row('ln_Q'),:))]*100)*4; CPI=(pi_ss+Yf(row('pi_au'),:))*4;
CASH=(i_ss+Yf(row('i_au'),:))*4; URATE=u_ss+Yf(row('u_gap'),:)*100; Y10=(i_ss+tp_ss+Yf(row('i_10y'),:))*4;

fid=fopen('forecast_currentvintage.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('############ AU-PAC CURRENT-VINTAGE FORECAST (jump-off 2026Q1) ############');
p('INDICATIVE: self-pulled RBA/ABS data 2026-06-28; AU output gap = Hamilton(2018) on real GDP.');
p('AUTHORITATIVE inputs to 2026Q1: real GDP (H1), cash rate (F1.1), 10y (F2.1), CPI q/q (G1).');
p('MODEL-IMPUTED (not reliably fetchable): US gap+CPI, consumption/investment growth, wages. FLAG CPI may be SA.');
p('jump-off sanity: max|state|=%.1f. Hamilton gap 2026Q1=%.2f%% (spliced to E-SAT gap -0.99%% @2024Q4).', max(abs(y0)), gapA(5));
p('');
p('Recent AU data pulled (2025Q1..2026Q1): cash %.2f/%.2f/%.2f/%.2f/%.2f ; 10y %.2f/%.2f/%.2f/%.2f/%.2f ; CPIqq %.1f/%.1f/%.1f/%.1f/%.1f', cashA, i10A, cpiA);
p('GDP q/q growth: %.2f/%.2f/%.2f/%.2f/%.2f%% ; jump-off output gap (spliced) %.2f%%', diff(log(gv(end-5:end)))*100, OBS(end,1)*100);
p('');
p('FORECAST from 2026Q1 (annualised %%):');
p('  %-18s | %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8');
rr=@(l,x) p('  %-18s | %6.2f %6.2f %6.2f %6.2f %6.2f', l, x(2),x(3),x(5),x(7),x(9));
rr('Real GDP growth',GDPg); rr('CPI inflation',CPI); rr('Unemployment rate',URATE); rr('Cash rate',CASH); rr('10y yield',Y10);
p('##########################################################################');
fclose(fid);
