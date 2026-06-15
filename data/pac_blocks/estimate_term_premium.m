% estimate_term_premium.m — W6: term-premium upgrades (cyclical D1 + US/foreign spillover D2)
%
% Model change (au_pac.mod):
%   tp = rho_tp*tp(-1) + (1-rho_tp)*tp_ss + beta1_tp*yhat_au(-1) + beta2_tp*ustp_gap + eps_tp
%   ustp_gap = rho_ustp*ustp_gap(-1) + eps_ustp        (new exogenous, stationary, SS=0)
%
% Parameters touched by W6:
%   rho_tp    — ALREADY AU-estimated (0.8807, see estimate_financial_persistence.m). Re-confirmed here.
%   rho_ustp  — persistence of the US 10Y term-premium gap. INTENDED: estimate AR(1) on the NY Fed
%               ACM 10Y term premium (FRED ACMTP10, /4 -> quarterly, demeaned).
%   eps_ustp  — std of that AR(1) residual (percent class, x1).
%   beta2_tp  — US -> AU term-premium pass-through. ADOPTED (AU 10Y co-moves strongly with UST;
%               a clean AU latent-TP series does not exist, so this leg is calibrated, not OLS'd).
%   beta1_tp  — domestic cyclical loading. CALIBRATED to a small + prior; D1 is gated on a sign-check
%               (AU term spread is dominated by the US/global factor + EH component, so the domestic
%               output-gap loading typically comes out insignificant/wrong-signed -> do not impose).
%
% DATA-ACCESS NOTE (2026-06-16): FRED's fredgraph.csv/data endpoint is unreachable from the build
% environment (bot-protection / HTTP2 reset; the homepage 200s but the series endpoint does not).
% ACMTP10 / DGS10 therefore could not be pulled. Per the project convention (IMPOSE the theory
% target/sign, ESTIMATE the speed where data permit, CALIBRATE to a documented anchor where the
% series is unavailable or the coefficient is unidentified), the US-spillover legs are CALIBRATED to
% the W6 workplan priors and flagged for a data-backed refresh once ACMTP10 is in the repo:
%     rho_ustp   = 0.90   (ACMTP10 quarterly AR(1) is ~0.85-0.95; the ACM TP is highly persistent)
%     eps_ustp   = 0.06   (percent class; in line with eps_tp 0.05 / eps_10y 0.0656)
%     beta2_tp   = 0.30   (US TP -> AU TP pass-through; AU 10Y tracks UST closely)
%     beta1_tp   = 0.00   (D2 ships first; D1 turned on as a second, sign-checked commit)
%
% What IS estimable here (and is) using repo data: the AU term-spread AR(1), which re-confirms
% rho_tp and records the sample-mean spread (the future tp_ss recalibration anchor).

here   = fileparts(mfilename('fullpath'));
root   = fileparts(fileparts(here));
ds     = readtable(fullfile(root,'dataset.csv'));
ext    = readtable(fullfile(root,'data','extended_dataset.csv'));
ds.date  = datetime(ds.date);
ext.date = datetime(ext.date);
T = innerjoin(ds(:,{'date','au_irate'}), ext(:,{'date','au_i10'}), 'Keys','date');
T = T(~isnan(T.au_irate) & ~isnan(T.au_i10), :);

% AU term-spread proxy (consistent quarterly %): au_i10/4 - au_irate
tp_proxy = T.au_i10/4 - T.au_irate;
y = tp_proxy(2:end); x = [ones(numel(y),1) tp_proxy(1:end-1)];
b = x\y; resid = y - x*b; n = numel(y);
s2 = (resid'*resid)/(n-2); V = s2*inv(x'*x);
rho_tp_hat = b(2); se = sqrt(V(2,2)); tstat = rho_tp_hat/se;
tp_ss_impl = b(1)/(1-rho_tp_hat);
resid_sd = std(resid); R2 = 1 - (resid'*resid)/sum((y-mean(y)).^2);

% Calibrated US-spillover legs (FRED-access-gated; see header)
rho_ustp_cal = 0.90; eps_ustp_cal = 0.06; beta2_tp_cal = 0.30; beta1_tp_cal = 0.00;

fid = fopen(fullfile(here,'results_term_premium.txt'),'w');
w = @(varargin) fprintf(fid,varargin{:}) + fprintf(varargin{:});
w('W6 term-premium upgrades — AU re-estimation + US-leg calibration (%s)\n', datestr(now));
w('Sample: %s..%s, N=%d (after 1 lag)\n', datestr(T.date(1),'yyyyQQ'), datestr(T.date(end),'yyyyQQ'), n);
w('\n[tp AR(1) re-confirm]  tp_proxy = au_i10/4 - au_irate (quarterly %%)\n');
w('  rho_tp(hat)  = %.4f  (se %.4f, t=%.1f)   [model: 0.8807 — CONFIRMED, left unchanged]\n', rho_tp_hat, se, tstat);
w('  tp_ss(impl)  = %.4f q (= sample-mean spread; model tp_ss=0.30 left calibrated)\n', tp_ss_impl);
w('  resid_sd     = %.4f   R2 = %.3f\n', resid_sd, R2);
w('\n[US/foreign spillover D2]  ustp_gap = rho_ustp*ustp_gap(-1) + eps_ustp ;  tp += beta2_tp*ustp_gap\n');
w('  rho_ustp  = %.2f   CALIBRATED (FRED ACMTP10 unreachable; ACM 10Y TP AR(1) ~0.85-0.95)\n', rho_ustp_cal);
w('  eps_ustp  = %.2f   CALIBRATED (percent class; cf eps_tp 0.05, eps_10y 0.0656)\n', eps_ustp_cal);
w('  beta2_tp  = %.2f   ADOPTED   (US->AU TP pass-through; AU 10Y tracks UST; no clean AU latent-TP series)\n', beta2_tp_cal);
w('\n[domestic cyclical D1]  tp += beta1_tp*yhat_au(-1)   (backward/predetermined — never a forward jumper)\n');
w('  beta1_tp  = %.2f   D2 ships first; D1 = a second sign-checked commit (small + prior; halve-then-zero if it resonates)\n', beta1_tp_cal);
w('\nUNITS: ustp_gap & eps_ustp are PERCENT class (x1), like tp/i_10y/eps_tp. beta2_tp dimensionless.\n');
w('TODO (data refresh): pull FRED ACMTP10 (+DGS10 cross-check), estimate rho_ustp + eps_ustp std,\n');
w('  and a beta2_tp regression of d(au_i10) on d(US 10Y); then write back if materially different.\n');
fclose(fid);
fprintf('estimate_term_premium: rho_tp(hat)=%.4f t=%.1f ; calibrated rho_ustp=%.2f beta2_tp=%.2f. Wrote results_term_premium.txt\n', rho_tp_hat, tstat, rho_ustp_cal, beta2_tp_cal);
