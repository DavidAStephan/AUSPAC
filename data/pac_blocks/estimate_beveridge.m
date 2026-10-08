% estimate_beveridge.m -- estimate the PEER-A buffer-stock Beveridge block (au_pac.mod BEVERIDGE=2)
% against ABS data. Produces: bev_slope (equilibrium/trend Beveridge slope), kappa_buf (vacancies vs
% the employment gap), b_fill_n (vacancy-filling friction in the employment ECM), plus rho_v / eps_v-std
% (variant-1 reference). xi_match is CALIBRATED (needs hires-flow data we don't have) at the
% Petrongolo-Pissarides consensus 0.5 and only used to build q_gap for the b_fill_n regression.
%
% Data (all quarterly, ABS):
%   vacancies V (persons, SA) : ABS 6354.0 via OECD/FRED LMJVTTUVAUQ647S (see abs_6354_*README.md)
%   unemployment rate u (%)   : extended_dataset.csv au_urate  (ABS 6202)
%   employment E (persons, SA): extended_dataset.csv au_employment (ABS 6202)
% Labour force LF = E/(1-u/100); vacancy rate vr = 100*V/LF; unemployed U = LF*u/100; tightness th=V/U.
% Trends: two-sided HP(1600) (project convention, pac_helpers/hp_filter.m).
clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir,'data','pac_helpers'));

% ---------- load ----------
ext = readtable(fullfile(projectdir,'data','extended_dataset.csv'));
ed  = datetime(ext.date);
jv  = readtable(fullfile(projectdir,'data','abs_rba','abs_6354_job_vacancies_via_fred.csv'));
jd  = datetime(jv.observation_date);
V_all = jv.LMJVTTUVAUQ647S;

% align vacancies onto the extended-dataset quarterly grid by exact quarter
qk = @(d) year(d)*4 + ceil(month(d)/3);
ke = qk(ed); kj = qk(jd);
T = numel(ed);
V = nan(T,1);
for t=1:T, ix=find(kj==ke(t),1); if ~isempty(ix), V(t)=V_all(ix); end, end

u = ext.au_urate;            % %
E = ext.au_employment;       % persons
LF = E ./ (1 - u/100);       % persons
vr = 100 * V ./ LF;          % vacancy rate, %
U  = LF .* u/100;            % unemployed, persons
th = V ./ U;                 % tightness V/U

lnV=log(V); lnvr=log(vr); lnE=log(E); lnth=log(th);

% ---------- COVID dummies + sample ----------
yr=year(ed); qq=ceil(month(ed)/3);
d20q2 = double(yr==2020 & qq==2);
d20q3 = double(yr==2020 & qq==3);
covid_full = (yr==2020) | (yr==2021);    % robustness exclusion window

fprintf('sample: %s .. %s ; vacancy non-missing obs = %d (2008Q3-2009Q3 survey suspension dropped)\n',...
    datestr(ed(1),'yyyyQQ'), datestr(ed(end),'yyyyQQ'), sum(~isnan(V)));
fprintf('units check: median E=%.0f  median V=%.0f  median vr=%.2f%%  median u=%.2f%%\n', ...
    median(E,'omitnan'), median(V,'omitnan'), median(vr,'omitnan'), median(u,'omitnan'));

% ---------- HP trends/gaps (need contiguous non-NaN -> interpolate the 08-09 gap for the filter,
%            then only USE valid rows in the regressions) ----------
hpf = @(x) hp_local(x);
[u_tr,  u_c]   = hpf(u);
[lnvr_tr,lnvr_c]= hpf(lnvr);
[lnV_tr, lnV_c] = hpf(lnV);
[lnE_tr, lnE_c] = hpf(lnE);
[lnth_tr,lnth_c]= hpf(lnth);

XI_MATCH = 0.50;                       % CALIBRATED (Petrongolo-Pissarides); used only to build q_gap
q_gap = -XI_MATCH * lnth_c;            % vacancy-filling-rate gap = -xi*tightness gap
validV = ~isnan(V);

lag1=@(x)[NaN;x(1:end-1)];
report=struct();

% ============ (1) bev_slope : equilibrium (trend) Beveridge slope  d ln(vr_trend)/d(u_trend) ============
% regress the TREND log vacancy RATE on the TREND unemployment rate (pp). Captures how the equilibrium
% vacancy rate shifts with the NAIRU. Model: vstar_gap = -bev_slope*u_star_gap -> bev_slope = -slope.
m1 = validV;
X1=[ones(sum(m1),1), u_tr(m1)]; y1=lnvr_tr(m1);
[b1,se1,t1,R21]=ols_with_se(X1,y1);
bev_slope = -b1(2);
report.bev_slope=bev_slope; report.bev_slope_se=se1(2); report.bev_slope_R2=R21;

% full-sample (all-frequency) Beveridge slope for reference: ln(vr) on u
m1f = validV & ~isnan(lnvr);
X1f=[ones(sum(m1f),1), u(m1f), d20q2(m1f), d20q3(m1f)]; y1f=lnvr(m1f);
[b1f,se1f,t1f,R21f]=ols_with_se(X1f,y1f);
report.bev_slope_full=-b1f(2); report.bev_slope_full_t=t1f(2); report.bev_slope_full_R2=R21f;

% ============ (2) kappa_buf : cyclical vacancies vs the employment gap ============
% v_gap = kappa_buf*(n_hat - ln_n_level). Empirical proxy for excess labour demand = the cyclical
% employment gap (detrended log E). Regress the cyclical log-VACANCY gap on it.
m2 = validV & ~isnan(lnV_c) & ~isnan(lnE_c);
X2=[ones(sum(m2),1), lnE_c(m2), d20q2(m2), d20q3(m2)]; y2=lnV_c(m2);
[b2,se2,t2,R22]=ols_with_se(X2,y2);
kappa_buf=b2(2);
report.kappa_buf=kappa_buf; report.kappa_buf_t=t2(2); report.kappa_buf_R2=R22;
% robustness ex-COVID
m2r=m2 & ~covid_full;
[b2r,~,t2r,~]=ols_with_se([ones(sum(m2r),1), lnE_c(m2r)], lnV_c(m2r));
report.kappa_buf_exCOVID=b2r(2); report.kappa_buf_exCOVID_t=t2r(2);

% ============ (3) b_fill_n : vacancy-filling friction in the employment growth eq ============
% augmented reduced-form employment ECM:
%   dlnE_t = c + phi*dlnE_{t-1} + gamma*emp_gap_{t-1} + b_fill_n*q_gap_{t-1} (+COVID)
% coeff on q_gap(-1) = b_fill_n (the model's leg + b_fill_n*q_gap(-1) in diff(ln_n_level_nm)).
dlnE = [NaN; diff(lnE)]*100;               % q/q % (match model n growth units ~ *100 fraction? keep %)
% build lags on the full vector first, then mask:
dlnE_l1=lag1(dlnE); empgap_l1=lag1(lnE_c); qgap_l1=lag1(q_gap);
m3 = validV & ~isnan(dlnE) & ~isnan(dlnE_l1) & ~isnan(empgap_l1) & ~isnan(qgap_l1);
X3=[ones(sum(m3),1), dlnE_l1(m3), empgap_l1(m3), qgap_l1(m3), d20q2(m3), d20q3(m3)]; y3=dlnE(m3);
[b3,se3,t3,R23]=ols_with_se(X3,y3);
b_fill_n=b3(4);
report.b_fill_n=b_fill_n; report.b_fill_n_se=se3(4); report.b_fill_n_t=t3(4); report.b_fill_n_R2=R23;

% ============ (4) variant-1 reference: vacancy-gap persistence rho_v + eps_v std ============
m4 = validV & ~isnan(lnV_c) & ~isnan(lag1(lnV_c));
lnVc_l1=lag1(lnV_c);
[b4,~,t4]=ols_with_se([ones(sum(m4),1), lnVc_l1(m4)], lnV_c(m4));
report.rho_v=b4(2); report.rho_v_t=t4(2);
resid_v = lnV_c(m4) - [ones(sum(m4),1), lnVc_l1(m4)]*b4;
report.eps_v_std = std(resid_v);
report.vgap_std  = std(lnV_c(validV & ~isnan(lnV_c)));

% ---------- report ----------
pr=@(s,v,extra)fprintf('  %-26s %10.4f   %s\n',s,v,extra);
fprintf('\n================= BEVERIDGE ESTIMATES (au_pac.mod BEVERIDGE=2) =================\n');
fprintf('(1) bev_slope  (equilibrium v* vs NAIRU): d ln(vr_trend)/d(u_trend) = %.4f\n', b1(2));
pr('bev_slope = -slope', report.bev_slope, sprintf('se %.3f, trend-R2 %.3f', report.bev_slope_se, report.bev_slope_R2));
pr('  [full-sample ref slope]', report.bev_slope_full, sprintf('t %.1f, R2 %.2f', report.bev_slope_full_t, report.bev_slope_full_R2));
fprintf('(2) kappa_buf  (cyclical vacancies per unit employment gap):\n');
pr('kappa_buf', report.kappa_buf, sprintf('t %.1f, R2 %.2f', report.kappa_buf_t, report.kappa_buf_R2));
pr('  [ex-COVID]', report.kappa_buf_exCOVID, sprintf('t %.1f', report.kappa_buf_exCOVID_t));
fprintf('(3) b_fill_n   (filling friction q_gap(-1) in dlnE eq):\n');
pr('b_fill_n', report.b_fill_n, sprintf('se %.3f, t %.1f, R2 %.2f', report.b_fill_n_se, report.b_fill_n_t, report.b_fill_n_R2));
fprintf('(4) variant-1 reference:\n');
pr('rho_v (vacancy-gap AR1)', report.rho_v, sprintf('t %.1f', report.rho_v_t));
pr('eps_v std (log)', report.eps_v_std, sprintf('vgap std %.3f', report.vgap_std));
fprintf('xi_match = %.2f  (CALIBRATED: Petrongolo-Pissarides; hires-flow data unavailable)\n', XI_MATCH);
fprintf('===============================================================================\n');

% ---------- save ----------
report.xi_match=XI_MATCH; report.generated=datestr(now);
save(fullfile(projectdir,'data','pac_blocks','results_beveridge.mat'),'-struct','report');
fid=fopen(fullfile(projectdir,'data','pac_blocks','results_beveridge.txt'),'w');
fprintf(fid,'Beveridge / vacancy estimates (au_pac.mod BEVERIDGE=2)\nGenerated %s\n\n',report.generated);
fprintf(fid,'ABS 6354 vacancies (OECD/FRED LMJVTTUVAUQ647S) + ABS 6202 u/employment; HP(1600) trends.\n\n');
fprintf(fid,'bev_slope        = %.4f  (se %.3f)  [equilibrium v* vs NAIRU]\n',report.bev_slope,report.bev_slope_se);
fprintf(fid,'  full-samp slope= %.4f  (t %.1f)\n',report.bev_slope_full,report.bev_slope_full_t);
fprintf(fid,'kappa_buf        = %.4f  (t %.1f)   ex-COVID %.4f (t %.1f)\n',report.kappa_buf,report.kappa_buf_t,report.kappa_buf_exCOVID,report.kappa_buf_exCOVID_t);
fprintf(fid,'b_fill_n         = %.4f  (se %.3f, t %.1f)\n',report.b_fill_n,report.b_fill_n_se,report.b_fill_n_t);
fprintf(fid,'rho_v (ref)      = %.4f\n',report.rho_v);
fprintf(fid,'eps_v std (ref)  = %.4f\n',report.eps_v_std);
fprintf(fid,'xi_match         = %.2f (CALIBRATED)\n',XI_MATCH);
fclose(fid);
fprintf('wrote results_beveridge.mat + .txt\n');

% ---- local HP wrapper: linearly interpolate interior NaNs (08-09 gap) so the two-sided filter runs;
%      callers mask to valid rows anyway.
function [tr,gp]=hp_local(x)
    x=x(:); n=numel(x); idx=(1:n)'; ok=~isnan(x);
    xi=x; xi(~ok)=interp1(idx(ok),x(ok),idx(~ok),'linear','extrap');
    [tr,gp]=hp_filter(xi,1600);
    tr(~ok)=NaN; gp(~ok)=NaN;   % don't report trend/gap where raw was missing
end
