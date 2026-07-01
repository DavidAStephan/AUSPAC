%% prepare_trade_price_data.m — Phase L2 trade/price OLS data layer
%
% Builds quarterly series for the trade, deflator, and spread OLS:
%   pcom_lvl, dln_pcom   — RBA I02 commodity price index (A$), q-avg of monthly
%   twi_lvl, dln_twi     — RBA F11 trade-weighted index, q-avg of monthly
%   s_gap_proxy          — log TWI minus HP trend (quarterly)
%   pi_x_obs, pi_m_obs   — ABS 5206 IPD export / import % chg (q/q)
%   pi_g_obs             — ABS 5206 IPD government consumption % chg
%   pi_ib_obs, pi_ih_obs — ABS 5206 IPD private GFCF % chg
%   pi_q_obs             — ABS 5206 IPD GDP % chg
%   x_vol, m_vol         — ABS 5206 chain-volume exports / imports
%   dln_x, dln_m         — log-diff trade volumes
%
% Output: data/trade_price_data.mat
%
% DATA-LAYER MIGRATION (feat-model-data-layer): the raw commodity/IPD/volume reads
% below are sourced from get_series() -- the single source of truth over the
% consolidated model_data_{quarterly,annual}.csv -- instead of inline readtable of the
% raw abs_*/rba_* files. Migrated (byte-identical, validated on common quarters, max|diff|=0):
%   GRCPAIAD   -> pcom (RBA I02, quarterly avg of monthly)
%   ABS 5206 IPD (abs_5206_ipd.xlsx) -- all columns now via get_series/gs_align:
%     A2303799R -> pi_x_full  (col 75, Exports deflator % chg)
%     A2303801R -> pi_m_full  (col 76, Imports deflator % chg)
%     A2303803V -> pi_q_full  (col 77, GDP deflator % chg)
%     A2303739L -> pi_g_full  (col 44, General govt FCE deflator % chg)
%     A2303773T -> pi_ib_full (col 62, Private GFCF deflator % chg)
%     A2303769A -> pi_ih_full (col 49, Private GFCF Dwellings Total % chg)
%     A2303728F -> p_X_lvl    (col 37, Exports IPD level)
%     A2303729J -> p_M_lvl    (col 38, Imports IPD level)
%     A2303730T -> p_Q_lvl    (col 39, GDP IPD level)
%   ABS 5206 chain volumes (abs_5206_vol.xlsx) -- all columns now via get_series/gs_align:
%     A2304114F -> x_vol      (col 121, SA exports)
%     A2304115J -> m_vol      (col 122, SA imports)
%     A2304080V -> g_vol      (col 86,  SA General govt FCE)
%   Migrated columns are aligned onto the raw table's own date column + joint NaN mask
%   (year*4+quarter key) so the exact quarter grid downstream is preserved.
% NOT migrated (genuinely un-mappable -- would change the series):
%   F11 TWI    -- manifest FXRTWI is built from rba_f11_exchange.csv (daily avg) with
%                 NO pre-2009 history (starts 2023); this script concatenates the pre-2009
%                 + current MONTHLY XLS and q-averages, so the two differ (max|diff|~0.61
%                 on the 225 common quarters) -> left inline. See §"F11 TWI" below.

clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(projectdir, 'data'));                 % get_series (single source of truth)
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

%% I02 commodity (RBA I02, A$) -- via get_series (was inline readtable + q-avg of monthly)
% MIGRATED: get_series('GRCPAIAD') is already the quarterly average of the monthly RBA
% I02 A$ index (reader rba_i02 -> qavg), byte-identical to the former accum_q(monthly)
% path on the common quarters (max|diff| ~ 5e-13). It is padded to the consolidated CSV
% date grid, so drop NaN quarters to reproduce the exact q_pcom_dates/q_pcom the monthly
% accum_q produced. First-of-quarter datetimes match accum_q's datetime(yy,(qn-1)*3+1,1).
fprintf('Loading I02 commodity index ...\n');
[pcom_qd_all, pcom_qv_all] = get_series('GRCPAIAD');
mask = ~isnan(pcom_qv_all);
q_pcom_dates = datetime(year(pcom_qd_all(mask)), (quarter(pcom_qd_all(mask))-1)*3+1, 1);
q_pcom       = pcom_qv_all(mask);
fprintf('  I02: %d quarterly obs from %s to %s\n', numel(q_pcom), ...
        datestr(min(q_pcom_dates),'yyyy-Qq'), datestr(max(q_pcom_dates),'yyyy-Qq'));

%% F11 TWI — concatenate pre-2009 history + current
fprintf('Loading F11 exchange rates ...\n');
T_f11a = readtable(fullfile(projectdir,'data','abs_rba','rba_f11_pre2009.xls'), ...
                   'Sheet','Data','VariableNamingRule','preserve');
T_f11b = readtable(fullfile(projectdir,'data','abs_rba','rba_f11_exchange.xls'), ...
                   'Sheet','Data','VariableNamingRule','preserve');
% pre-2009 file: col 15 = TWI; current file: col 3 = TWI
dates_f11_raw = [T_f11a{:,1}; T_f11b{:,1}];
twi_raw       = [T_f11a{:,15}; T_f11b{:,3}];
if iscell(dates_f11_raw)
    dates_f11 = NaT(numel(dates_f11_raw),1);
    for i=1:numel(dates_f11_raw)
        v = dates_f11_raw{i};
        if isdatetime(v), dates_f11(i)=v;
        elseif ischar(v) || isstring(v)
            d = datetime(v);
            if isnat(d)
                d = datetime(v,'InputFormat','MMM-yyyy');
            end
            dates_f11(i)=d;
        end
    end
elseif isdatetime(dates_f11_raw)
    dates_f11 = dates_f11_raw;
end
if iscell(twi_raw)
    twi_m = NaN(numel(twi_raw),1);
    for i=1:numel(twi_raw)
        v = twi_raw{i};
        if isnumeric(v), twi_m(i)=v;
        elseif ischar(v) || isstring(v), twi_m(i)=str2double(v);
        end
    end
else
    twi_m = twi_raw;
end
mask = ~isnat(dates_f11) & ~isnan(twi_m);
dates_f11 = dates_f11(mask); twi_m = twi_m(mask);
fprintf('  F11: %d monthly obs from %s to %s\n', numel(twi_m), ...
        datestr(min(dates_f11),'yyyy-mm'), datestr(max(dates_f11),'yyyy-mm'));

%% Quarterly aggregation helper
quarter_avg = @(dt, x) accum_q(dt, x);

% q_pcom_dates/q_pcom set above from get_series('GRCPAIAD'); TWI (not migrated) still q-avg here.
[q_twi_dates,  q_twi]  = accum_q(dates_f11, twi_m);

fprintf('  Quarterly: pcom %d obs (%s..%s), twi %d obs (%s..%s)\n', ...
        numel(q_pcom), datestr(q_pcom_dates(1),'yyyy-Qq'), datestr(q_pcom_dates(end),'yyyy-Qq'), ...
        numel(q_twi),  datestr(q_twi_dates(1),'yyyy-Qq'),  datestr(q_twi_dates(end),'yyyy-Qq'));

%% ABS 5206 IPD percentage changes (already quarterly)
% MIGRATED: every IPD column below now comes from get_series (single source of truth) via
% gs_align onto the raw IPD table's quarter grid (year*4+quarter key). Byte-identical to the
% former cell_to_num(T_ipd{:,K}) on every masked row (max|diff| = 0, NaN pattern identical);
% verified end-to-end against a rebuilt consolidated CSV. The raw table is still read only to
% reconstruct ipd_dates (the quarter grid + joint NaN mask the migrated columns align onto).
%   col 37 A2303728F  Exports IPD level        -> p_X_lvl   (contains rebasing jumps, older obs)
%   col 38 A2303729J  Imports IPD level        -> p_M_lvl
%   col 39 A2303730T  GDP IPD level            -> p_Q_lvl
%   col 44 A2303739L  Govt FCE deflator % chg  -> pi_g_full
%   col 49 A2303769A  Priv GFCF Dwellings % chg-> pi_ih_full
%   col 62 A2303773T  Priv GFCF deflator % chg -> pi_ib_full
%   col 75 A2303799R  Exports deflator % chg   -> pi_x_full
%   col 76 A2303801R  Imports deflator % chg   -> pi_m_full
%   col 77 A2303803V  GDP deflator % chg       -> pi_q_full
fprintf('Loading ABS 5206 IPD ...\n');
T_ipd = readtable(fullfile(projectdir,'data','abs_rba','abs_5206_ipd.xlsx'), ...
                  'Sheet','Data1','VariableNamingRule','preserve');
ipd_dates = T_ipd{:,1};
if iscell(ipd_dates)
    dt_ipd = NaT(numel(ipd_dates),1);
    for i=1:numel(ipd_dates)
        v = ipd_dates{i};
        if isdatetime(v), dt_ipd(i)=v;
        elseif ischar(v) || isstring(v), dt_ipd(i)=datetime(v);
        end
    end
    ipd_dates = dt_ipd;
end
% IPD %-change columns (already quarterly), aligned onto ipd_dates by quarter key:
pi_x_full   = gs_align('A2303799R', ipd_dates);   % Exports deflator % chg (was get_col(75))
pi_m_full   = gs_align('A2303801R', ipd_dates);   % Imports deflator % chg (was get_col(76))
pi_q_full   = gs_align('A2303803V', ipd_dates);   % GDP deflator % chg     (was get_col(77))
pi_g_full   = gs_align('A2303739L', ipd_dates);   % General government FCE deflator % chg (was get_col(44))
pi_ib_full  = gs_align('A2303773T', ipd_dates);   % Private GFCF deflator % chg (was get_col(62))
pi_ih_full  = gs_align('A2303769A', ipd_dates);   % Private GFCF Dwellings Total % chg (was get_col(49))
% IPD levels, aligned onto ipd_dates by quarter key:
p_X_lvl     = gs_align('A2303728F', ipd_dates);   % Exports IPD level (was get_col(37))
p_M_lvl     = gs_align('A2303729J', ipd_dates);   % Imports IPD level (was get_col(38))
p_Q_lvl     = gs_align('A2303730T', ipd_dates);   % GDP IPD level     (was get_col(39))
mask = ~isnat(ipd_dates) & ~isnan(pi_q_full);
ipd_dates = ipd_dates(mask);
pi_x_full = pi_x_full(mask); pi_m_full = pi_m_full(mask); pi_q_full = pi_q_full(mask);
pi_g_full = pi_g_full(mask); pi_ib_full = pi_ib_full(mask); pi_ih_full = pi_ih_full(mask);
p_X_lvl = p_X_lvl(mask); p_M_lvl = p_M_lvl(mask); p_Q_lvl = p_Q_lvl(mask);
fprintf('  ABS 5206 IPD: %d quarterly obs from %s to %s\n', numel(pi_x_full), ...
        datestr(min(ipd_dates),'yyyy-Qq'), datestr(max(ipd_dates),'yyyy-Qq'));

%% ABS 5206 chain volumes for trade (xlsx — longer than csv)
fprintf('Loading ABS 5206 chain volumes (xlsx) ...\n');
T_vol = readtable(fullfile(projectdir,'data','abs_rba','abs_5206_vol.xlsx'), ...
                  'Sheet','Data1','VariableNamingRule','preserve');
% FIX 2026-05-30: cols 39/40/6 are the ABS TREND (Henderson-smoothed) block, NOT
% seasonally adjusted. Estimating short-run trade dynamics on the Trend series gave
% a spurious AR(1)=0.74 (mechanical smoothing), which drove the 11Q/14Q IRF
% oscillation (former §6.6 b1_x=0.87 -> §6.11 0.30 -> §6.12 constraint were all
% symptom-treatment). Switched to the SEASONALLY ADJUSTED chain-volume columns:
%   121 Exports (A2304114F), 122 Imports (A2304115J), 86 Govt FCE (A2304080V).
% SA export-growth AR(1) ~ 0.0 -> no oscillation. See working paper §6.13.
ix_x = 121; ix_m = 122; ix_g = 86;
fprintf('  Cols: X=%d M=%d G=%d\n', ix_x, ix_m, ix_g);
% Build the raw table's date grid first, then align the migrated series onto it by quarter key.
vol_dates = T_vol{:,1};
if iscell(vol_dates)
    dt_vol = NaT(numel(vol_dates),1);
    for i=1:numel(vol_dates), v=vol_dates{i}; if ischar(v)||isstring(v), dt_vol(i)=datetime(v); elseif isdatetime(v), dt_vol(i)=v; end; end
    vol_dates = dt_vol;
end
% MIGRATED: SA chain-volume exports/imports/govt-FCE from get_series, aligned onto vol_dates by
% quarter key. Byte-identical to cell_to_num(T_vol{:,121/122/86}) on every masked row
% (max|diff| = 0, NaN pattern identical); the ~isnat & ~isnan(x_vol_full) mask is unchanged.
x_vol_full = gs_align('A2304114F', vol_dates);   % was cell_to_num(T_vol{:,ix_x})
m_vol_full = gs_align('A2304115J', vol_dates);   % was cell_to_num(T_vol{:,ix_m})
g_vol_full = gs_align('A2304080V', vol_dates);   % govt FCE volume (was cell_to_num(T_vol{:,ix_g}))
mask = ~isnat(vol_dates) & ~isnan(x_vol_full);
vol_dates = vol_dates(mask); x_vol_full = x_vol_full(mask); m_vol_full = m_vol_full(mask); g_vol_full = g_vol_full(mask);
fprintf('  ABS 5206 vol: %d obs from %s to %s\n', numel(x_vol_full), ...
        datestr(min(vol_dates),'yyyy-Qq'), datestr(max(vol_dates),'yyyy-Qq'));

dln_x_full = [NaN; diff(log(x_vol_full))*100];
dln_m_full = [NaN; diff(log(m_vol_full))*100];
dln_g_full = [NaN; diff(log(g_vol_full))*100];

%% s_gap_proxy: log TWI - HP trend (lambda=1600 quarterly)
ln_twi = log(q_twi);
ln_twi_trend = hp_filter(ln_twi, 1600);
s_gap_proxy = ln_twi - ln_twi_trend;       % units: log points (small)
dln_twi = [NaN; diff(ln_twi)*100];

%% dln_pcom: log-diff of commodity price (q/q, %)
dln_pcom = [NaN; diff(log(q_pcom))*100];

%% Save
out.q_pcom_dates  = q_pcom_dates;
out.pcom_lvl      = q_pcom;
out.dln_pcom      = dln_pcom;
out.q_twi_dates   = q_twi_dates;
out.twi_lvl       = q_twi;
out.dln_twi       = dln_twi;
out.s_gap_proxy   = s_gap_proxy;
out.ipd_dates     = ipd_dates;
out.pi_x_obs      = pi_x_full;
out.pi_m_obs      = pi_m_full;
out.pi_q_obs      = pi_q_full;
out.pi_g_obs      = pi_g_full;
out.pi_ib_obs     = pi_ib_full;
out.pi_ih_obs     = pi_ih_full;
out.p_X_lvl       = p_X_lvl;
out.p_M_lvl       = p_M_lvl;
out.p_Q_lvl       = p_Q_lvl;
out.vol_dates     = vol_dates;
out.x_vol         = x_vol_full;
out.m_vol         = m_vol_full;
out.g_vol         = g_vol_full;
out.dln_x         = dln_x_full;
out.dln_m         = dln_m_full;
out.dln_g         = dln_g_full;

save(fullfile(projectdir, 'data', 'trade_price_data.mat'), '-struct', 'out');
fprintf('\nWrote trade_price_data.mat\n');

%% Helper functions
function v = gs_align(name, target_dates)
    % Read a QUARTERLY series from get_series (single source of truth) and align it onto
    % target_dates by year*4+quarter key, returning a column the same length as
    % target_dates with NaN where the series has no observation for that quarter. This
    % lets a migrated column drop straight into the raw table's date grid + joint mask.
    [gd, gv] = get_series(name);
    kg = year(gd)*4 + quarter(gd);
    kt = year(target_dates)*4 + quarter(target_dates);
    v = nan(numel(kt), 1);
    [tf, loc] = ismember(kt, kg);
    v(tf) = gv(loc(tf));
end

function y = cell_to_num(c)
    if iscell(c)
        y = NaN(numel(c),1);
        for i=1:numel(c)
            v = c{i};
            if isnumeric(v), y(i)=v;
            elseif ischar(v) || isstring(v), y(i)=str2double(v);
            end
        end
    elseif isnumeric(c)
        y = c;
    elseif isdatetime(c)
        y = datenum(c);
    end
end

function [q_dates, q_vals] = accum_q(monthly_dates, monthly_vals)
    % Average within each quarter
    qy = year(monthly_dates);
    qq = ceil(month(monthly_dates)/3);
    keys = qy*10 + qq;
    [u, ~, ix] = unique(keys);
    q_vals = accumarray(ix, monthly_vals, [], @(x) mean(x,'omitnan'));
    q_dates = NaT(numel(u),1);
    for k=1:numel(u)
        yy = floor(u(k)/10); qn = mod(u(k),10);
        q_dates(k) = datetime(yy, (qn-1)*3+1, 1);
    end
end

function trend = hp_filter(y, lambda)
    n = numel(y); valid = ~isnan(y);
    if sum(valid) < 4, trend = NaN(n,1); return; end
    yv = y(valid); m = numel(yv);
    I = speye(m);
    D = spdiags([ones(m,1), -2*ones(m,1), ones(m,1)], 0:2, m-2, m);
    A = I + lambda * (D' * D);
    tv = A \ yv;
    trend = NaN(n,1); trend(valid) = tv;
end
