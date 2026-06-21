%% estimate_trade_imports.m — single-equation OLS for AU aggregate imports
%
% Model equation (au_pac.mod line 1344):
%   dln_m_ne_t = b0_m_ne · m_ne_gap_{t-1} + b1_m_ne · dln_m_ne_{t-1} + iad_t + eps
% where m_ne_gap = beta_m_ne · ln_d_iad - ln_m_level + gamma_m_ne · s_gap.
%
% Since 95% of imports are non-energy (w_m_ne=0.95), we estimate the aggregate
% imports OLS and use the result for the non-energy block. Energy block keeps
% wp1044 calibration (b0_m_e=0.11, b1_m_e=0.38, beta_m_e=1.0, gamma_m_e=-0.19).
%
% iad enters with unit elasticity per model equation; we compute iad_data from
% weighted final-demand growth and use it as a known offset.

clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

D = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
E = load(fullfile(projectdir, 'dynare', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'dynare', 'estimation_meta.mat'));

% wp1044 iad weights (from au_pac.mod lines 819-823)
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;

%% Align series — use vol_dates as master
qkey = @(d) year(d)*10 + ceil(month(d)/3);
master_dates = D.vol_dates;
T = numel(master_dates);
mk = qkey(master_dates);

dln_m = D.dln_m;
dln_x = D.dln_x;
dln_g = D.dln_g;
ln_m  = log(D.m_vol);

% est_data dln_c, dln_ib
est_start = M.meta.sample_start;
n_est     = numel(E.dln_c);
est_dates = est_start + calquarters(0:n_est-1);
ek = qkey(est_dates);

dln_c_full  = NaN(T,1);
dln_ib_full = NaN(T,1);
for t=1:T
    ix = find(ek==mk(t), 1);
    if ~isempty(ix)
        dln_c_full(t)  = E.dln_c(ix);
        dln_ib_full(t) = E.dln_ib(ix);
    end
end

% dln_ih: SA Private GFCF Dwellings-Total. Read BY SERIES ID (drift-proof), NOT a blind index.
% DATA-AUDIT FIX 2026-06-22 (TX-F1): the old `{:,12}` was A2304223T "GFCF Ownership transfer costs"
% (Series Type = TREND) mislabeled "Dwellings-Total" -> wrong series AND Trend (the b1_x bug family).
% Correct SA series is A2304098T (was MATLAB col 91). Looked up + SA-asserted so an ABS re-layout can't drift it.
vol_xlsx = fullfile(projectdir,'data','abs_rba','abs_5206_vol.xlsx');
meta = readcell(vol_xlsx, 'Sheet','Data1', 'Range','1:10');   % ABS metadata: row3=Series Type, row10=Series ID
ih_col = find(strcmp(strtrim(string(meta(10,:))), 'A2304098T'), 1);
assert(~isempty(ih_col), 'TX-F1: A2304098T (SA Dwellings-Total) not found in abs_5206_vol.xlsx');
assert(contains(string(meta(3,ih_col)),'Seasonally Adjusted'), ...
       'TX-F1: A2304098T col Series Type = "%s", expected Seasonally Adjusted', string(meta(3,ih_col)));
T_vol = readtable(vol_xlsx, 'Sheet','Data1','VariableNamingRule','preserve');
ih_lvl_raw = T_vol{:, ih_col};  % A2304098T, SA, "Private; GFCF - Dwellings - Total"
if iscell(ih_lvl_raw)
    ih_lvl = NaN(numel(ih_lvl_raw),1);
    for i=1:numel(ih_lvl_raw)
        v=ih_lvl_raw{i}; if isnumeric(v),ih_lvl(i)=v; elseif ischar(v)||isstring(v), ih_lvl(i)=str2double(v); end
    end
else
    ih_lvl = ih_lvl_raw;
end
mask = ~isnan(ih_lvl);
dln_ih_aligned = NaN(T,1);
% Use the same accumulated approach: index by vol_dates (same order)
ix_in_vol = find(~isnan(D.x_vol));
dln_ih_arr = [NaN; diff(log(ih_lvl(mask)))*100];
% Recover positions in full master
ih_dates_full = T_vol{:,1};
if iscell(ih_dates_full)
    dt = NaT(numel(ih_dates_full),1);
    for i=1:numel(ih_dates_full), v=ih_dates_full{i}; if ischar(v)||isstring(v), dt(i)=datetime(v); elseif isdatetime(v), dt(i)=v; end; end
    ih_dates_full = dt;
end
ih_dates_valid = ih_dates_full(mask);
ihk = qkey(ih_dates_valid);
for t=1:T
    ix = find(ihk==mk(t), 1);
    if ~isempty(ix), dln_ih_aligned(t) = dln_ih_arr(ix); end
end

%% Compute iad_data
iad_data = w_iad_ne_c * dln_c_full + w_iad_ne_ib * dln_ib_full + ...
           w_iad_ne_ih * dln_ih_aligned + w_iad_ne_g * dln_g + ...
           w_iad_ne_x * dln_x;

%% Compute ln_d_iad (cumulative) — required for the LR target
% Construction: ln_d_iad starts at 0 at first valid obs, accumulates iad_data
ln_d_iad = NaN(T,1);
first_valid = find(~isnan(iad_data),1);
if ~isempty(first_valid)
    ln_d_iad(first_valid) = 0;
    for t=first_valid+1:T
        if ~isnan(iad_data(t))
            ln_d_iad(t) = ln_d_iad(t-1) + iad_data(t)/100;  % iad in %, convert to log
        else
            ln_d_iad(t) = ln_d_iad(t-1);
        end
    end
end


% s_gap aligned
twi_k = qkey(D.q_twi_dates);
s_gap_full = NaN(T,1);
for t=1:T
    ix = find(twi_k==mk(t),1);
    if ~isempty(ix), s_gap_full(t) = D.s_gap_proxy(ix); end
end

%% === dl RE-ESTIMATION: two-step Engle-Granger, unit demand elasticity imposed ========
% Theory cointegrating vector: ln_m = a + 1.0*ln_d_iad + delta*t + gamma*s_gap + z,
% with the income elasticity IMPOSED at 1.0 (FR-BDF/ECB-MC) and a deterministic
% import-penetration TREND delta*t to clean the residual (AU imports secularly outgrow
% demand). Step 1 recovers (delta, gamma) and the stationary gap z; Step 2 estimates
% the ECM speed b0 on z(-1). Model gap m_ne_gap = ln_d_iad - ln_m + gamma*s_gap (+trend),
% so z = (ln_m - ln_d_iad) - delta*t - gamma*s_gap = -(m_ne_gap minus trend); ECM coef
% on z(-1) is -b0 (expect <0: imports above target -> import growth slows).
lag1 = @(x) [NaN; x(1:end-1)];
tt   = (1:T)';                                   % deterministic trend (quarters)
penratio = (ln_m - ln_d_iad) * 100;              % import/demand log ratio, % scale (unit elasticity)

% mining-boom slope ramp (iron-ore/LNG, 2004-2014) for an optional break in step 1
boom = zeros(T,1);
for t=1:T
    yr = year(master_dates(t)) + (quarter(master_dates(t))-1)/4;
    boom(t) = max(0, min(1, (yr-2004)/(2014-2004)));
end

fprintf('\n========= dl imports re-estimation (beta_m_ne IMPOSED = 1.0, two-step EG) =========\n');
for sp = 1:2
    if sp==1
        X1 = [ones(T,1), tt, s_gap_full];          c1 = {'const','trend','s_gap'};  nm='trend only';
    else
        X1 = [ones(T,1), tt, s_gap_full, boom];    c1 = {'const','trend','s_gap','boom'}; nm='trend + mining-boom';
    end
    v1 = ~any(isnan([X1, penratio]),2);
    [b1c,~,t1,R1,~,N1] = ols_with_se(X1(v1,:), penratio(v1));
    fprintf('\n--- STEP 1 (levels, %s; N=%d, R^2=%.3f) : (ln_m - ln_d_iad)*100 ---\n', nm, N1, R1);
    for k=1:numel(c1), fprintf('  %-10s %+10.4f (t=%+.2f)\n', c1{k}, b1c(k), t1(k)); end
    gamma_est = b1c(3);                            % coef on s_gap = gamma (level)
    % build residual z over full T
    z = NaN(T,1); z(v1) = penratio(v1) - X1(v1,:)*b1c;
    % STEP 2: ECM speed on z(-1)
    y2 = dln_m - iad_data;
    X2 = [ones(T,1), lag1(z), lag1(dln_m)];
    v2 = ~any(isnan([X2, y2]),2);
    [b2,~,t2,R2,~,N2] = ols_with_se(X2(v2,:), y2(v2));
    b0 = -b2(2); b1 = b2(3);
    fprintf('  STEP 2 (ECM; N=%d, R^2=%.3f): z(-1) coef %+0.4f (t=%+.2f) ; dln_m(-1) %+0.4f (t=%+.2f)\n', ...
            N2, R2, b2(2), t2(2), b2(3), t2(3));
    fprintf('  => b0_m_ne(speed)=%+.4f (t=%+.2f) ; gamma_m_ne=%+.3f ; b1_m_ne=%+.4f ; penetration delta=%+.4f%%/q\n', ...
            b0, t2(2), gamma_est, b1, b1c(2));
end
