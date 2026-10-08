%% estimate_rer_commodity.m  --  commodity-currency elasticity of the real AUD (2026-06-02)
%
% The DSGE-benchmark comparison (dsge-aus, dsge-aus-smaller) showed a 10% commodity shock should
% APPRECIATE the real AUD ~+1.4%, driving the expansionary income/disinflation channels. Our s_gap
% equation (au_pac.mod) is pure UIP — NO terms-of-trade term — so the AUD barely moves (+0.11%). Estimate
% the commodity-currency elasticity to wire in (the AUD-ToT relationship is one of the strongest RER
% relationships in macro; Chen-Rogoff, RBA).
%
% RER proxy: s_gap_proxy = log(TWI) - HP trend (RBA F11; pre2009 col15 + exchange col3, q-avg). CONVENTION:
%   TWI up = AUD APPRECIATION => s_gap_proxy up = appreciation.  The MODEL's s_gap is OPPOSITE (up=DEPRECIATION:
%   UIP term -alpha_s*pv_i_uip, PPP term +alpha_s*(pi_au_gap-pi_us_gap), +beta_pm_ne*s_gap on import prices).
%   So the model coefficient on the commodity term = -(estimated s_gap_proxy elasticity).
% Driver: pcom_gap = AR(0.92) accumulator of 100*dln(log RBA i02 commodity, q-avg) -- the SAME object the model
%   feeds (au_pac.mod pcom_gap), in pp.  Estimate s_gap_proxy(pp) ~ const + pcom_gap.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
% Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/pac_blocks/estimate_rer_commodity.m'))"

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
absdir = fullfile(projectdir, 'data', 'abs_rba');
addpath(fullfile(projectdir, 'data'));   % get_series (consolidated model-data, single source of truth)

%% --- commodity (RBA i02): col4=US$ (WORLD price, exogenous) via get_series ---
% The A$ index embeds the exchange rate (dln A$ ~ dln world - dln AUD), so it is the WRONG driver for the
% commodity-CURRENCY relationship (gives a spurious negative). Use the US$/world price (GRCPAIUSD, col4) for
% the appreciation elasticity; the model's commodity shock eps_pcom represents this exogenous world boom.
% MIGRATED: get_series('GRCPAIUSD') is the consolidated quarterly average of the monthly RBA i02 US$ index
% (reader rba_i02 col4), byte-identical to the former qavg(coerce(rba_i02 col4)). Drop NaN-padded quarters.
[gdU, gvU] = get_series('GRCPAIUSD'); okU = ~isnan(gvU);
qdc = datetime(year(gdU(okU)), (quarter(gdU(okU))-1)*3+1, 1);   % quarterly datetimes (first month of quarter)
qpc = gvU(okU);                                                 % US$/world price, q-avg

%% --- TWI (RBA F11: pre2009 col15 + exchange col3) -> quarterly avg ---
Ta = readtable(fullfile(absdir,'rba_f11_pre2009.xls'),'Sheet','Data','VariableNamingRule','preserve');
Tb = readtable(fullfile(absdir,'rba_f11_exchange.xls'),'Sheet','Data','VariableNamingRule','preserve');
[da, ta_] = coerce([Ta{:,1}], Ta{:,15});
[db, tb_] = coerce([Tb{:,1}], Tb{:,3});
dt = [da; db]; tw = [ta_; tb_];
[dt, ix] = sort(dt); tw = tw(ix);
[qdt, qtw] = qavg(dt, tw);

%% --- align by quarter key ---
ka = year(qdc)*4 + quarter(qdc);
kb = year(qdt)*4 + quarter(qdt);
[~, ia, ib] = intersect(ka, kb);
lnpcom = log(qpc(ia)); lntwi = log(qtw(ib));
qkey = ka(ia);
fprintf('aligned sample n=%d (%dQ%d .. %dQ%d)\n', numel(qkey), ...
    floor(qkey(1)/4), mod(qkey(1)-1,4)+1, floor(qkey(end)/4), mod(qkey(end)-1,4)+1);

%% --- RER gap (pp, up=appreciation) and commodity AR(0.92) accumulator (pp) ---
s_gap_proxy = (lntwi - hp_trend(lntwi)) * 100;   % pp
dln_pcom = 100 * [NaN; diff(lnpcom)];            % pp
rho = 0.92; pcom_gap = nan(size(dln_pcom)); acc = 0;
for t = 1:numel(dln_pcom)
    if isnan(dln_pcom(t)), pcom_gap(t)=NaN; continue; end
    acc = rho*acc + dln_pcom(t); pcom_gap(t) = acc;
end
fprintf('std(s_gap_proxy)=%.2f pp, std(pcom_gap)=%.2f pp, corr=%.3f\n', ...
    std(s_gap_proxy,'omitnan'), std(pcom_gap,'omitnan'), ...
    corr(s_gap_proxy(~isnan(pcom_gap)), pcom_gap(~isnan(pcom_gap))));

%% --- DIAGNOSTICS: the commodity-currency relationship at different frequencies ---
fprintf('\n--- diagnostics (commodity currency relationship) ---\n');
fprintf('  corr(ln_twi, ln_pcom) LEVELS                 = %+.3f\n', corr(lntwi, lnpcom));
gtwi = (lntwi - hp_trend(lntwi))*100; gpc = (lnpcom - hp_trend(lnpcom))*100;  % consistent HP-gaps, pp
[bh,th,r2h,~] = ols(gtwi, [ones(numel(gtwi),1), gpc]);
fprintf('  HP-gap(ln_twi) ~ HP-gap(ln_pcom): beta=%+.4f (t=%+.2f) R2=%.3f  [consistent filters]\n', bh(2),th(2),r2h);
dtwi=100*[NaN;diff(lntwi)]; dpc=100*[NaN;diff(lnpcom)]; vg=~isnan(dtwi)&~isnan(dpc);
[bg,tg,r2g,~]=ols(dtwi(vg),[ones(sum(vg),1),dpc(vg)]);
fprintf('  dln_twi ~ dln_pcom (growth):       beta=%+.4f (t=%+.2f) R2=%.3f\n', bg(2),tg(2),r2g);
% LEVELS cointegrating elasticity (the equilibrium commodity-currency relation)
[bL,tL,r2L,dwL]=ols(lntwi,[ones(numel(lntwi),1), lnpcom]);
fprintf('  ln_twi ~ ln_pcom LEVELS:           elast=%+.4f (t=%+.2f) R2=%.3f DW=%.2f [cointegrating]\n', bL(2),tL(2),r2L,dwL);

%% --- regressions ---
v = ~isnan(s_gap_proxy) & ~isnan(pcom_gap);
y = s_gap_proxy(v);
X0 = [ones(sum(v),1), pcom_gap(v)];
[b0,t0,r20,dw0] = ols(y, X0);
fprintf('\n[s_gap_proxy ~ pcom_gap]  (up=appreciation)\n');
fprintf('   const   = %+.4f (t=%+.2f)\n   beta    = %+.4f (t=%+.2f)\n   R2=%.3f DW=%.2f N=%d\n', ...
    b0(1),t0(1), b0(2),t0(2), r20, dw0, sum(v));
% lagged commodity (the model term uses contemporaneous pcom_gap; report both)
sg = s_gap_proxy; pg = pcom_gap;
vl = ~isnan(sg(2:end)) & ~isnan(pg(1:end-1)); yl=sg([false;vl]);
Xl=[ones(sum(vl),1), pg([vl;false])];
[bl,tl,r2l,~]=ols(yl,Xl);
fprintf('[s_gap_proxy ~ pcom_gap(-1)]  beta=%+.4f (t=%+.2f) R2=%.3f\n', bl(2),tl(2),r2l);

fprintf('\n=> commodity-currency elasticity (appreciation, s_gap_proxy units) ~ %+.4f\n', b0(2));
fprintf('=> MODEL coefficient (s_gap up=DEPRECIATION) = -%.4f on pcom_gap\n', b0(2));
fprintf('   i.e. add to au_pac.mod s_gap eq:  - beta_s_tot*pcom_gap,  beta_s_tot=%.4f\n', b0(2));
fprintf('   (commodity boom -> pcom_gap>0 -> s_gap DOWN -> AUD appreciation, matching the DSGEs)\n');

fid=fopen(fullfile(projectdir,'data','pac_blocks','results_rer_commodity.txt'),'w');
fprintf(fid,'Commodity-currency elasticity of the real AUD (s_gap_proxy=log TWI - HP trend, pp; up=appreciation)\n');
fprintf(fid,'driver = pcom_gap = AR(0.92) accumulator of dln_pcom (pp), the model regressor\n\n');
fprintf(fid,'s_gap_proxy ~ pcom_gap:    beta=%+.4f (t=%+.2f) R2=%.3f N=%d\n', b0(2),t0(2),r20,sum(v));
fprintf(fid,'s_gap_proxy ~ pcom_gap(-1):beta=%+.4f (t=%+.2f) R2=%.3f\n', bl(2),tl(2),r2l);
fprintf(fid,'\nMODEL (s_gap up=DEPRECIATION): coefficient = -%.4f on pcom_gap (beta_s_tot=%.4f)\n', b0(2),b0(2));
fclose(fid);
fprintf('\nwrote results_rer_commodity.txt\n');

%% ---- helpers ----
function [d, v] = coerce(draw, vraw)
    n = numel(draw); d = NaT(n,1); v = nan(n,1);
    for i=1:n
        x = draw(i); if iscell(x), x=x{1}; end
        if isdatetime(x), d(i)=x;
        elseif isnumeric(x) && ~isnan(x), d(i)=datetime(x,'ConvertFrom','excel');
        elseif ischar(x)||isstring(x)
            dd=datetime(x,'InputFormat','dd-MMM-yyyy'); if isnat(dd), dd=datetime(x,'InputFormat','MMM-yyyy'); end
            if isnat(dd), try dd=datetime(x); catch, end; end
            d(i)=dd;
        end
        y = vraw(i); if iscell(y), y=y{1}; end
        if isnumeric(y), v(i)=y; elseif ischar(y)||isstring(y), v(i)=str2double(y); end
    end
    m=~isnat(d)&~isnan(v); d=d(m); v=v(m);
end
function [qd, qv] = qavg(d, v)
    k = year(d)*4 + quarter(d);
    [u,~,g] = unique(k);
    qv = accumarray(g, v, [], @mean);
    yy = floor((u-1)/4); qq = mod(u-1,4)+1;
    qd = datetime(yy, (qq-1)*3+1, 1);
end
function tr = hp_trend(y, lam)
    if nargin<2, lam=1600; end
    y=y(:); n=numel(y); I=speye(n); e=ones(n,1);
    D=spdiags([e -2*e e],0:2,n-2,n);
    tr = (I + lam*(D'*D)) \ y;
end
function [b,t,r2,dw] = ols(y,X)
    b=(X'*X)\(X'*y); e=y-X*b; n=numel(y); k=size(X,2);
    s2=(e'*e)/(n-k); se=sqrt(diag(s2*inv(X'*X))); t=b./se;
    r2=1-(e'*e)/sum((y-mean(y)).^2); dw=sum(diff(e).^2)/(e'*e);
end
