function D = f6_data()
%F6_DATA  Current-vintage (1993Q1-2026Q1) household/consumption panel for the
%         F6 re-estimation of the AUSPAC consumption PAC short run.
%
% Sourcing (ABS for every AU series, per the repo data-sourcing policy):
%   abs_5206_87  household final consumption expenditure, chain volume SA   (data/abs_rba/abs_5206_vol.csv col 87)
%   A2303940R    household FCE implicit price deflator, SA                  (data/abs_rba/abs_5206_ipd.xlsx)
%   A2302915V    compensation of employees, SA                              (data/abs_rba/abs_5206_household_income.xlsx)
%   manual_data_quarterly.csv  au_gdp_cvm, au_cpi, au_cash_rate, au_10y, au_employment
%                              (the ONLY source reaching 2026Q1; read-only here)
%
% Every series is READ, never rebuilt. No file under data/ or dynare/ is written.
%
% Units returned (all "percent class", pp per quarter, so that a regression of
% dln_c on any of them returns a coefficient directly comparable with the
% au_pac.mod display-space value):
%   dln_c, pi_c, pi_w, dln_n, wb, i_au, i_10y, i_gap, yhat_au, dy_bar   -> pp
%   ecm, c_star, lc100                                                  -> pp (log x 100)
%   r_LH, r_LH_gap                                                      -> annualised pp

pd = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(pd,'data'));
addpath(fullfile(pd,'data','pac_helpers'));

%% ---- manual quarterly panel (current vintage, to 2026Q1) -------------------
M = readtable(fullfile(pd,'data','manual_data_quarterly.csv'));
dates = datetime(M.date);
nQ = numel(dates);
assert(nQ >= 132, 'manual panel shorter than expected');

%% ---- ABS series through get_series (single source of truth) ---------------
[dC, cvol] = get_series('abs_5206_87');    % HH FCE chain volume SA
[dP, pC]   = get_series('A2303940R');      % HH FCE IPD SA
[dW, coe]  = get_series('A2302915V');      % compensation of employees SA

C   = align_q(cvol, dC, dates);
PC  = align_q(pC,   dP, dates);
COE = align_q(coe,  dW, dates);
N   = M.au_employment;

% cross-check the manual consumption column against the ABS volume series
cc = ~isnan(C) & ~isnan(M.au_consumption_cvm);
relerr = max(abs(C(cc) - M.au_consumption_cvm(cc)) ./ abs(C(cc)));
fprintf('[f6_data] ABS abs_5206_87 vs manual au_consumption_cvm: max rel diff %.2e (n=%d)\n', relerr, sum(cc));

%% ---- transformations -------------------------------------------------------
d1 = @(x) [NaN; diff(x)];

lc      = log(C);
lc100   = lc*100;
dln_c   = 100*d1(lc);                    % consumption growth, pp/q
pi_c    = 100*d1(log(PC));               % consumption-deflator inflation, pp/q
pi_cpi  = 100*d1(log(M.au_cpi));         % CPI inflation, pp/q  (model's pi_au)
pi_w    = 100*d1(log(COE./N));           % AENA per employee, pp/q  (build_from_manual:37 form)
dln_n   = 100*d1(log(N));                % employment growth, pp/q

% P1 leg regressor, EXACTLY the model object:
%   alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1)))
% In pp-on-pp space that is  (pi_w - pi_c) + dln_n  =  100*dlog(COE/P_C)
% i.e. REAL WAGE-BILL GROWTH. Both forms computed; they agree to rounding.
wb      = pi_w - pi_c + dln_n;
wb_dir  = 100*d1(log(COE./PC));
fprintf('[f6_data] wage-bill identity check: max|wb - 100*dlog(COE/P_C)| = %.3e\n', ...
        max(abs(wb - wb_dir),[],'omitnan'));

i_au    = M.au_cash_rate/4;              % quarterly %, per build_from_manual:26
i_10y   = M.au_10y/4;                    % quarterly %
loggdp  = log(M.au_gdp_cvm);
yhat_au = 100*(loggdp - hp_tr(loggdp,1600));   % HP(1600) output gap, pp

i_bar   = hp_tr(i_au, 1600);
i_gap   = i_au - i_bar;                  % policy-rate gap, pp/q  (LIVE b2_c regressor class)

% real long rate, annualised, and its cyclical gap (FR-BDF beta_3 regressor class)
r_LH     = 4*(i_10y - pi_c);
r_LH_gap = r_LH - hp_tr(r_LH,1600);
d_r_LH_gap = d1(r_LH_gap);

% trend consumption growth / growth-neutrality regressor
dy_bar  = hp_tr(100*d1(loggdp), 1600);

%% ---- ECM target: Eq-33 form re-fit on the current vintage ------------------
% c* = 100*HPtrend(log C) + a0 + a1*real_rate_gap   (prepare_l2_data.m:296-312 form,
% reproduced by estimate_pac_consumption.m:66-78 on the ABS trend).
lc_trend = hp_tr(lc,1600);
y33  = (lc - lc_trend)*100;
v33  = ~isnan(y33) & ~isnan(r_LH_gap);
X33  = [ones(sum(v33),1), r_LH_gap(v33)];
b33  = (X33'*X33)\(X33'*y33(v33));
c_star = lc_trend*100 + b33(1) + b33(2)*r_LH_gap;
ecm    = c_star - lc100;                 % c* - c, pp  (enter LAGGED)

%% ---- HtM control: real wage-bill gap relative to the output gap ------------
% Live analogue of b_HtM*(wt_H_real_gap - yhat_au): wt_H_real_gap is the real
% household labour-income gap. Constructed here as the HP(1600) gap of
% log(COE/P_C), in pp, minus the output gap.
lwb      = log(COE./PC);
wtH_gap  = 100*(lwb - hp_tr(lwb,1600));
HtM_leg  = wtH_gap - yhat_au;

%% ---- COVID dummies ---------------------------------------------------------
yr = year(dates); qt = quarter(dates);
dum = @(y,q) double(yr==y & qt==q);
d20q1 = dum(2020,1); d20q2 = dum(2020,2); d20q3 = dum(2020,3); d20q4 = dum(2020,4);

D = struct('dates',dates,'nQ',nQ,'dln_c',dln_c,'lc100',lc100,'c_star',c_star, ...
           'ecm',ecm,'pi_c',pi_c,'pi_cpi',pi_cpi,'pi_w',pi_w,'dln_n',dln_n, ...
           'wb',wb,'i_au',i_au,'i_10y',i_10y,'i_gap',i_gap,'r_LH',r_LH, ...
           'r_LH_gap',r_LH_gap,'d_r_LH_gap',d_r_LH_gap,'yhat_au',yhat_au, ...
           'dy_bar',dy_bar,'wtH_gap',wtH_gap,'HtM_leg',HtM_leg, ...
           'd20q1',d20q1,'d20q2',d20q2,'d20q3',d20q3,'d20q4',d20q4, ...
           'a0_eq33',b33(1),'a1_eq33',b33(2));
end

%% ---------------------------------------------------------------------------
function vq = align_q(src, src_dates, tgt)
key_s = year(src_dates)*4 + quarter(src_dates);
key_t = year(tgt)*4 + quarter(tgt);
vq = nan(numel(tgt),1);
for i = 1:numel(tgt)
    m = find(key_s == key_t(i), 1);
    if ~isempty(m), vq(i) = src(m); end
end
end

function trend = hp_tr(y, lambda)
% HP(1600) trend, NaN-safe on the interior, identical construction to
% estimate_pac_consumption.m:hp_trend_local.
y = y(:); n = numel(y); trend = nan(n,1);
valid = find(~isnan(y)); if numel(valid) < 4, return; end
lo = valid(1); hi = valid(end); span = lo:hi; ys = y(span);
nm = isnan(ys);
if any(nm), idx = find(~nm); ys = interp1(idx, ys(idx), 1:numel(ys), 'linear')'; end
ns = numel(ys); e = ones(ns,1);
D2 = spdiags([e -2*e e], 0:2, ns-2, ns);
A = speye(ns) + lambda*(D2'*D2);
trend(span) = A\ys;
end
