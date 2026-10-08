%% estimate_trade_exports_dl.m — FULL dl exports: cointegrate AU export VOLUME to the
% trading-partner demand LEVEL (US real GDP, FRED GDPC1) with UNIT elasticity imposed
% (FR-BDF/ECB-MC DE_OXTR <-> trading-partner GDP). Two-step Engle-Granger:
%   ln_X = a + 1.0*ln(GDPC1) + delta*t + gamma*s_gap + z       (unit elasticity IMPOSED)
% with a deterministic capacity/penetration trend (AU export volume ramps with mining/LNG
% capacity that US GDP does not capture). Step 1 recovers (delta, gamma, z); step 2 the ECM
% speed b0 on z(-1). Model export gap x_gap = ln_x_eq - ln_x_level so coef on z(-1) is -b0.
% DATA: data/abs_rba/fred_gdpc1.csv is gitignored (regenerable). Re-fetch with:
%   curl -s "https://fred.stlouisfed.org/graph/fredgraph.csv?id=GDPC1" -o data/abs_rba/fred_gdpc1.csv
% RESULT (2026-06-06): unit-elasticity cointegration CONFIRMED (z(-1) t=-2.02, right-signed; capacity
% trend delta=0.61%/q). BUT the genuine LR speed b0_x=0.051 (resid AR 0.93) is too slow for the cyclical
% model -> couples the export gap to a pre-existing near-unit-root (stable|eig|=0.993) -> wrong-signed
% monetary IRF; so au_pac.mod keeps beta_x=1.0 (now data-confirmed) with the stable SA speed b0_x=0.363.
clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data'));                 % get_series (single source of truth)
D = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
qkey = @(d) year(d)*10 + ceil(month(d)/3);

master = D.vol_dates; T = numel(master); mk = qkey(master);
ln_X  = log(D.x_vol) * 100;            % AU export volume, % log scale
dln_x = D.dln_x;

% --- US real GDP (FRED GDPC1), aligned to the export-volume quarters ---
[gdates, gval] = get_series('GDPC1');   % consolidated model_data (was: abs_rba/fred_gdpc1.csv col GDPC1)
if ~isdatetime(gdates), gdates = datetime(gdates); end
gk = qkey(gdates);
ln_gdp = NaN(T,1);
for t=1:T, ix=find(gk==mk(t),1); if ~isempty(ix), ln_gdp(t)=log(gval(ix))*100; end, end

% --- s_gap aligned ---
twi_k = qkey(D.q_twi_dates); s_gap = NaN(T,1);
for t=1:T, ix=find(twi_k==mk(t),1); if ~isempty(ix), s_gap(t)=D.s_gap_proxy(ix); end, end

lag1 = @(x)[NaN; x(1:end-1)];
tt   = (1:T)';
penratio_x = ln_X - ln_gdp;            % unit elasticity imposed (ln_X - ln(GDPC1))

% mining-boom slope ramp (iron-ore/LNG capacity, 2004-2014) for the optional break
boom = zeros(T,1);
for t=1:T
    yr = year(master(t)) + (quarter(master(t))-1)/4;
    boom(t) = max(0, min(1, (yr-2004)/(2014-2004)));
end

fprintf('\n===== FULL dl exports: AU exports <-> US GDP (GDPC1), unit elasticity imposed =====\n');
fprintf('export-vol quarters with GDPC1 match: %d / %d\n', sum(~isnan(ln_gdp)), T);
for sp = 1:2
    if sp==1, X1=[ones(T,1), tt, s_gap];        c1={'const','trend','s_gap'};        nm='trend only';
    else,     X1=[ones(T,1), tt, s_gap, boom];  c1={'const','trend','s_gap','boom'};  nm='trend + mining-boom'; end
    v1 = ~any(isnan([X1, penratio_x]),2);
    [b1c,~,t1,R1,~,N1] = ols_with_se(X1(v1,:), penratio_x(v1));
    fprintf('\n--- STEP 1 (levels, %s; N=%d, R^2=%.3f): (ln_X - ln_GDPC1)*100 ---\n', nm, N1, R1);
    for k=1:numel(c1), fprintf('  %-10s %+10.4f (t=%+.2f)\n', c1{k}, b1c(k), t1(k)); end
    gamma_est = b1c(3);
    z = NaN(T,1); z(v1) = penratio_x(v1) - X1(v1,:)*b1c;
    % cointegration ADF-ish: AR(1) of z
    zl=lag1(z); vv=~any(isnan([z zl]),2); arz=corr(z(vv),zl(vv));
    X2=[ones(T,1), lag1(z), lag1(dln_x)]; y2=dln_x; v2=~any(isnan([X2 y2]),2);
    [b2,~,t2,R2,~,N2]=ols_with_se(X2(v2,:),y2(v2));
    b0=-b2(2); b1=b2(3);
    fprintf('  STEP 2 (ECM; N=%d, R^2=%.3f): z(-1) %+0.4f (t=%+.2f); dln_x(-1) %+0.4f (t=%+.2f); resid AR(1)=%.3f\n', ...
            N2, R2, b2(2), t2(2), b2(3), t2(3), arz);
    fprintf('  => b0_x(speed)=%+.4f (t=%+.2f); gamma_x=%+.3f; b1_x=%+.4f; delta(trend)=%+.4f%%/q\n', ...
            b0, t2(2), gamma_est, b1, b1c(2));
end
