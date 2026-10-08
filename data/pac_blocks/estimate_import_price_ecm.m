%% estimate_import_price_ecm.m — P-D: two-step Engle-Granger ECM for the non-energy import deflator
%
% FR-BDF (wp736 Eqs 88-89) models the import price as a TWO-STEP ECM that error-corrects
% to a cointegrating LEVEL target embedding the foreign competitors' price in domestic
% currency (which carries the exchange-rate LEVEL) -> PERMANENT exchange-rate pass-through.
%
% AUSPAC currently has a flow Phillips curve where the exchange rate enters only as the
% stationary s_gap; a CONTEMPORANEOUS flow OLS of pi_m on s_gap gave beta = -8.59 (wrong
% sign) and was reverted to wp1044 0.09. This script instead tests the LONG-RUN cointegration:
%
%   Step 1 (cointegrating level):  log p_M = c + beta0*log p_Q + b_fx*log TWI + resid
%       maps to FR-BDF p*_M = beta0*pQ + (1-beta0)*pcm_aud, with pcm_aud = -log TWI + const
%       (foreign competitors' price approximated as constant -> FX carried by the TWI level;
%        the plan's documented fallback). Long-run FX pass-through = -b_fx = (1-beta0)_implied.
%       TWI up = AUD appreciation -> import price down => expect b_fx < 0.
%   Engle-Granger:  ADF t-stat on resid(-1) (Delta resid = rho*resid(-1) + lags) -> cointegration
%       if t < ~-3.4 (2 regressors, ~5% Phillips-Ouliaris/MacKinnon critical value).
%   Step 2 (error-correction speed):  Delta log p_M = b_ECM*resid(-1) + short-run terms
%       b_ECM is the AU two-step ECM speed (FR-BDF ~ -0.07; must be negative for correction).
%
% Data: data/trade_price_data.mat (p_M_lvl, p_Q_lvl on ipd_dates; twi_lvl on q_twi_dates).
% Output: data/pac_blocks/results_import_price_ecm.txt

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
addpath(fullfile(proj,'data','pac_helpers'));
D = load(fullfile(proj,'data','trade_price_data.mat'));

%% ---- Align import/VA price levels (ipd_dates) with the TWI level (q_twi_dates) ----
ipd_d = D.ipd_dates(:);  twi_d = D.q_twi_dates(:);
% Align on CALENDAR QUARTER: IPD uses quarter-end months (Mar/Jun/Sep/Dec) while the TWI
% uses quarter-start months (Jan/Apr/Jul/Oct), so an exact datenum match fails. Map each
% date to a 0-indexed quarter key year*4 + floor((month-1)/3) which agrees for both.
qkey = @(d) year(d)*4 + floor((month(d)-1)/3);
[cd, ia, ib] = intersect(qkey(ipd_d), qkey(twi_d));
dates = ipd_d(ia);
lpM = log(D.p_M_lvl(ia));      % log import price level
lpQ = log(D.p_Q_lvl(ia));      % log VA (GDP) price level
ltwi = log(D.twi_lvl(ib));     % log nominal TWI (up = AUD appreciation)
% restrict to a clean common window with no NaNs
ok = isfinite(lpM) & isfinite(lpQ) & isfinite(ltwi);
dates = dates(ok); lpM = lpM(ok); lpQ = lpQ(ok); ltwi = ltwi(ok);
T = numel(lpM);
fprintf('Sample: %s .. %s  (T=%d)\n', datestr(dates(1)), datestr(dates(end)), T);

%% ---- Step 1: cointegrating regression (Engle-Granger) ----
X1 = [ones(T,1), lpQ, ltwi];
b1 = X1 \ lpM;
resid = lpM - X1*b1;
beta0_imp = b1(2);          % weight on VA price
b_fx      = b1(3);          % loading on log TWI (expect < 0)
fx_passthru = -b_fx;        % long-run FX pass-through = (1-beta0)_implied

% HAC (Newey-West) std errors, lag = floor(4*(T/100)^(2/9))
L = floor(4*(T/100)^(2/9));
u = resid; XtX = X1'*X1; S = (X1.*u)'*(X1.*u);
for l=1:L
  w = 1 - l/(L+1);
  G = (X1(1+l:end,:).*u(1+l:end))'*(X1(1:end-l,:).*u(1:end-l));
  S = S + w*(G+G');
end
Vb = (XtX\S)/XtX; se1 = sqrt(diag(Vb));
t_beta0 = beta0_imp/se1(2); t_bfx = b_fx/se1(3);

%% ---- Engle-Granger ADF on the residual (no constant; resid is mean-zero by OLS) ----
dres = diff(resid); rlag = resid(1:end-1);
% augment with p lags of dres
p = 4; Zadf = rlag;
for k=1:p, Zadf = [Zadf, [nan(k,1); dres(1:end-k)]]; end
yadf = dres;
good = all(isfinite([yadf, Zadf]),2);
badf = Zadf(good,:) \ yadf(good);
e_adf = yadf(good) - Zadf(good,:)*badf;
s2 = (e_adf'*e_adf)/(sum(good)-size(Zadf,2));
Vadf = s2*inv(Zadf(good,:)'*Zadf(good,:));
t_eg = badf(1)/sqrt(Vadf(1,1));   % ADF t on resid(-1); cointegration if < ~-3.4

%% ---- Step 2: error-correction speed ----
dlpM = diff(lpM); dlpQ = diff(lpQ); dltwi = diff(ltwi);
ec = resid(1:end-1);                      % lagged cointegrating residual
X2 = [ones(T-1,1), ec, [nan;dlpM(1:end-1)], dlpQ, dltwi];
y2 = dlpM;
g2 = all(isfinite([y2,X2]),2);
b2 = X2(g2,:) \ y2(g2);
e2 = y2(g2) - X2(g2,:)*b2;
s2b = (e2'*e2)/(sum(g2)-size(X2,2));
V2 = s2b*inv(X2(g2,:)'*X2(g2,:)); se2 = sqrt(diag(V2));
b_ECM = b2(2); t_ECM = b_ECM/se2(2);
b_sr_dpQ = b2(4); t_sr_dpQ = b2(4)/se2(4);   % short-run VA-price pass-through
b_sr_twi = b2(5); t_sr_twi = b2(5)/se2(5);   % short-run FX pass-through (on Dlog TWI; FR-BDF beta0*piCM)
b_sr_fx  = -b_sr_twi;                          % model term b_sr_pm*d(pcm_aud) ~ -coef*Dlog TWI (pcm_aud ~ -log TWI)
R2_2 = 1 - var(e2)/var(y2(g2));

%% ---- report ----
L_ = {};
L_{end+1} = '================ Import-price two-step Engle-Granger ECM (P-D) ================';
L_{end+1} = sprintf('Sample %s..%s  T=%d   HAC lag=%d', datestr(dates(1)), datestr(dates(end)), T, L);
L_{end+1} = '--- Step 1: cointegrating level  log p_M = c + beta0*log p_Q + b_fx*log TWI ---';
L_{end+1} = sprintf('  const      = %8.4f', b1(1));
L_{end+1} = sprintf('  beta0 (pQ) = %8.4f   (t=%.2f)   [VA-price weight; FR-BDF 0.56]', beta0_imp, t_beta0);
L_{end+1} = sprintf('  b_fx (TWI) = %8.4f   (t=%.2f)   [expect <0: AUD up -> imports cheaper]', b_fx, t_bfx);
L_{end+1} = sprintf('  => long-run FX pass-through (-b_fx) = %.4f   [FR-BDF (1-beta0)=0.44]', fx_passthru);
L_{end+1} = sprintf('  Engle-Granger ADF t on resid(-1)   = %.3f   [cointegrated if < ~-3.4]', t_eg);
L_{end+1} = '--- Step 2: error-correction  Dlog p_M = b_ECM*resid(-1) + AR + Dlog pQ + Dlog TWI ---';
L_{end+1} = sprintf('  b_ECM        = %8.4f   (t=%.2f)   [speed; must be <0; FR-BDF ~ -0.07]', b_ECM, t_ECM);
L_{end+1} = sprintf('  SR Dlog pQ   = %8.4f   (t=%.2f)   [short-run VA-price pass-through]', b_sr_dpQ, t_sr_dpQ);
L_{end+1} = sprintf('  SR Dlog TWI  = %8.4f   (t=%.2f)   [short-run FX; model b_sr_pm=-this=%.3f]', b_sr_twi, t_sr_twi, b_sr_fx);
L_{end+1} = sprintf('  R^2 (SR)     = %8.4f', R2_2);
L_{end+1} = '------------------------------------------------------------------------------';
if t_eg < -3.4 && b_fx < 0 && b_ECM < 0
  L_{end+1} = 'VERDICT: AU import prices COINTEGRATE with the FX level -> permanent pass-through identified.';
  L_{end+1} = sprintf('         Use estimated beta0=%.3f, FX pass-through=%.3f, b_ECM=%.3f.', beta0_imp, fx_passthru, b_ECM);
else
  L_{end+1} = 'VERDICT: cointegration weak / signs off -> IMPOSE FR-BDF beta0=0.44 (FX passthru 0.44);';
  L_{end+1} = sprintf('         estimate only b_ECM=%.3f (if <0) else fall back to -0.07.', b_ECM);
end
txt = strjoin(L_, '\n');
fprintf('\n%s\n', txt);
fid = fopen(fullfile(proj,'data','pac_blocks','results_import_price_ecm.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);
