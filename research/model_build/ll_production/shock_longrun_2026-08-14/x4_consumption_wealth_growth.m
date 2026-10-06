%% x4_consumption_wealth_growth.m -- does the SR consumption equation miss a FAST wealth channel?
%
% Context (2026-08-14 discussion): the live wealth channel is a LEVEL effect in the OCOR
% target (a_c_w = 0.1193 on the smoothed net-equity wealth_gap; rho_w = 0.9, b0_c = 0.2)
% so it transmits over years. The retired SR legs (alpha_c_w, b_HtM_*) were LEVEL gaps in a
% GROWTH equation -- the defect class -- and P5 found them insignificant. What has NOT been
% tested is a GROWTH-form SR leg: does lagged real wealth GROWTH predict consumption growth
% on top of the incumbent regressors? (The "fast" housing channel: equity withdrawal,
% sentiment, collateral.) Units match the equation: pp/q growth on pp/q growth.
%
% Regressors (all lagged -- predetermined, S11 inference-grade convention):
%   dnw  = 100*dlog(real household NET WORTH)        [ABS 5232 T35, deflated by CPI]
%   dph  = 100*dlog(real house prices)               [house_price_spliced.csv]
%   dfw  = 100*dlog(real household financial assets) [ABS 5232 T35 'Financial assets']
% A contemporaneous dph variant is reported as [info] only -- simultaneity (C -> prices via
% collateral/sentiment) makes it unidentified in OLS.
%
% Decision rule (coefficient policy): significant + right-signed + stable => propose the leg
% (estimate); insignificant => the SR omission stands as the documented family form.
% Evidence only; nothing written back to the model.

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(fileparts(here))));
f6   = fullfile(root,'research','comparators/cross_model_comparison_2026-08-08','p5','households_f6');
addpath(f6); addpath(fullfile(root,'data'));
addpath(fullfile(root,'data','pac_blocks','matlab_io'));
addpath(fullfile(root,'data','pac_helpers'));
D = f6_data();

L   = @(x) [NaN; x(1:end-1)];
one = ones(D.nQ,1);
kt  = year(D.dates)*4 + quarter(D.dates);
alignk = @(kk, vv) local_align(kk, vv, kt);

%% ---- wealth data ------------------------------------------------------------
[yq_ph, phv] = load_macro_csv(fullfile(root,'data','house_price_spliced.csv'), 'ph_spliced');
[yq_pi, piv] = load_macro_csv(fullfile(root,'dataset.csv'), 'au_pi');
fw_file = fullfile(root,'data','abs_rba','abs_5232_household_balance_sheet.xlsx');
mustNot = {'Percentage','Trend','Contributions','Index Points','Revision', ...
           'Currency','Securities','Loans','Shares','Insurance','Superannuation','receivable', ...
           'Liabilities','Non-financial','NET WORTH','assets -'};
[yq_fw, FWv] = load_abs_series(fw_file, 'Data1', {'Financial assets'}, mustNot, {'$ Billions'});
mustNotNW = {'Percentage','Trend','Contributions','Index Points','Revision'};
[yq_nw, NWv] = load_abs_series(fw_file, 'Data1', {'NET WORTH'}, mustNotNW, {'$ Billions'});

% CPI level from au_pi (%/q), cumulated on the aligned grid of each series
ph  = alignk(yq_ph, phv(:));
fw  = alignk(yq_fw, FWv(:));
nw  = alignk(yq_nw, NWv(:));
pic = alignk(yq_pi, piv(:));
cpi = nan(D.nQ,1); lvl = 1;
for t = 1:D.nQ
    if ~isnan(pic(t)), lvl = lvl*(1+pic(t)/100); end
    cpi(t) = lvl;   % base drift irrelevant -- only dlog is used
end
d1 = @(x) [NaN; diff(x)];
dph = 100*d1(log(ph./cpi));   % real house-price growth, pp/q
dfw = 100*d1(log(fw./cpi));   % real financial-asset growth, pp/q
dnw = 100*d1(log(nw./cpi));   % real net-worth growth, pp/q
fprintf('[x4] coverage: dph n=%d  dfw n=%d  dnw n=%d of %d\n', ...
    sum(~isnan(dph)), sum(~isnan(dfw)), sum(~isnan(dnw)), D.nQ);

dph_l = L(dph); dfw_l = L(dfw); dnw_l = L(dnw);

%% ---- incumbent frame (P5 S11 predetermined form) -----------------------------
ecm_l = L(D.ecm); dc_l = L(D.dln_c); ig_l = L(D.i_gap);
dyb_l = L(D.dy_bar); wb_l = L(D.wb); yh_l = L(D.yhat_au); htm_l = L(D.HtM_leg);
dum  = [D.d20q1, D.d20q2, D.d20q3, D.d20q4];
dumn = {'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
y = D.dln_c; yr = year(D.dates);

base = {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
        yh_l,'b3_c yhat(-1)'; htm_l,'b_HtM (wtH-yhat)(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
        wb_l,'alpha_c_wb wb(-1)'};

m_w    = ~isnan(dnw_l) & ~isnan(dph_l) & ~isnan(dfw_l);   % common wealth sample
w_noC  = ~(yr==2020 | yr==2021);
w_pre08= D.dates <= datetime(2007,10,1);
w_post08= D.dates >= datetime(2008,1,1);

R = {};
R{end+1} = runspec('S0   incumbent, wealth-data sample (baseline)', y, base, dum, dumn, m_w, D);
R{end+1} = runspec('W1   + dnw(-1)  [net worth growth]',            y, [base; {dnw_l,'alpha_w D(net worth)(-1)'}], dum, dumn, m_w, D);
R{end+1} = runspec('W2   + dph(-1)  [house price growth]',          y, [base; {dph_l,'alpha_ph D(house px)(-1)'}], dum, dumn, m_w, D);
R{end+1} = runspec('W3   + dfw(-1)  [fin asset growth]',            y, [base; {dfw_l,'alpha_fw D(fin assets)(-1)'}], dum, dumn, m_w, D);
R{end+1} = runspec('W4   + dph(-1) + dfw(-1)  [split]',             y, [base; {dph_l,'alpha_ph D(house px)(-1)'; dfw_l,'alpha_fw D(fin assets)(-1)'}], dum, dumn, m_w, D);
R{end+1} = runspec('W1   2020-21 DROPPED', y, [base; {dnw_l,'alpha_w D(net worth)(-1)'}], dum, dumn, m_w & w_noC, D);
R{end+1} = runspec('W2   2020-21 DROPPED', y, [base; {dph_l,'alpha_ph D(house px)(-1)'}], dum, dumn, m_w & w_noC, D);
R{end+1} = runspec('W2   pre-2008',  y, [base; {dph_l,'alpha_ph D(house px)(-1)'}], dum, dumn, m_w & w_pre08, D);
R{end+1} = runspec('W2   2008 on',   y, [base; {dph_l,'alpha_ph D(house px)(-1)'}], dum, dumn, m_w & w_post08, D);
R{end+1} = runspec('W2c  [info] CONTEMPORANEOUS dph(0) -- simultaneity-suspect', y, [base; {dph,'alpha_ph D(house px)(0)'}], dum, dumn, m_w, D);

%% ---- report ------------------------------------------------------------------
out = fullfile(here,'results_x4_consumption_wealth_growth.txt');
fid = fopen(out,'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('x4_consumption_wealth_growth -- GROWTH-form SR wealth legs on the incumbent consumption spec\n');
pr('generated %s\n', datestr(now));
pr('data: house_price_spliced.csv; ABS 5232 T35 financial assets + NET WORTH ($bn, deflated by au_pi CPI)\n');
pr('question: is a FAST (growth-form) wealth channel missing from the SR equation?\n');
pr('   (the live channel is the LEVEL effect in c_hat: a_c_w=0.1193 on the rho_w=0.9-smoothed net-equity gap)\n');
pr('units: pp/q on pp/q; inference OLS + Newey-West HAC(4); all wealth legs LAGGED except the [info] variant\n\n');
for i = 1:numel(R)
    s = R{i};
    pr('=== %s ===\n  N=%d  R2=%.4f  Rbar2=%.4f\n', s.title, s.n, s.R2, s.R2bar);
    pr('  %-34s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j = 1:numel(s.names)
        pr('  %-34s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j}, s.b(j), s.se_ols(j), s.t_ols(j), s.se_hac(j), s.t_hac(j));
    end
    pr('\n');
end
fclose(fid);
fprintf('\nWROTE %s\n', out);
type(out);

%% ------------------------------------------------------------------------------
function vq = local_align(ks, vs, kt)
vq = nan(numel(kt),1);
for i = 1:numel(kt)
    j = find(ks == kt(i), 1);
    if ~isempty(j), vq(i) = vs(j); end
end
end

function s = runspec(title, y, cols, dum, dumn, mask, D) %#ok<INUSD>
X = []; names = {};
for i = 1:size(cols,1), X = [X, cols{i,1}]; names{end+1} = cols{i,2}; end %#ok<AGROW>
if ~isempty(dum), X = [X, dum]; names = [names, dumn]; end
y = y(:);
v = mask(:) & ~any(isnan([X y]),2);
keep = true(1,size(X,2));
for j = 1:size(X,2), if all(X(v,j)==0), keep(j)=false; end; end
X = X(:,keep); names = names(keep);
Xv = X(v,:); yv = y(v);
n = numel(yv); k = size(Xv,2);
b = (Xv'*Xv)\(Xv'*yv);
e = yv - Xv*b;
s2 = (e'*e)/(n-k); XtXi = inv(Xv'*Xv);
se_ols = sqrt(diag(s2*XtXi));
Lg = 4; S = (Xv.*e)'*(Xv.*e);
for l = 1:Lg
    w = 1 - l/(Lg+1);
    G = (Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S = S + w*(G+G');
end
V = XtXi*S*XtXi * n/(n-k);
se_hac = sqrt(diag(V));
R2 = 1 - (e'*e)/sum((yv-mean(yv)).^2);
s = struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
           'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'R2bar',1-(1-R2)*(n-1)/(n-k),'n',n);
end
