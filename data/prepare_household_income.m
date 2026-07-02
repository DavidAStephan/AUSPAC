%% prepare_household_income.m — Construct Round 1.2 household labour+transfer
%% income series from ABS 5206 Table 20 + Table 23, splice CPI deflator,
%% and append wt_H_real_gap column to extended_dataset.csv.
%%
%% Source ABS series (Seasonally Adjusted, $ Millions, quarterly):
%%   A2302915V  Compensation of employees received by households (W_H)
%%   A2302919C  Social assistance benefits in cash received (TG_H detail)
%%   A2302939L  Gross disposable income (cross-check)
%%   A2304037L  Final consumption expenditure (deflator base)
%%
%% Round 1.2 channel (FR-BDF wp1044 §3.5.1 eq 35):
%%   + b_HtM · Delta[log(W_H + TG_H) - p_C - y_per_capita]
%%
%% wt_H_real_gap_t = log((W_H + TG_H)/p_C) - HP-trend
%%   (gap form, demeaned, ready to enter as a model state alongside yhat_au)
%%
%% Author: AUSPAC project, 2026-05-21.

clear; clc;

dataroot = fileparts(mfilename('fullpath'));
ext_csv  = fullfile(dataroot, 'extended_dataset.csv');

% Single-source-of-truth model-data layer (get_series / get_series_yq).
addpath(fullfile(dataroot, 'pac_blocks', 'matlab_io'));
addpath(dataroot);

assert(exist(ext_csv, 'file') == 2, 'Missing %s', ext_csv);

% --- Load Table 20 (via get_series_yq: model_data_quarterly.csv) ------------
fprintf('Reading household income series via get_series...\n');
[yq_hi, W_H]  = get_series_yq('A2302915V');   % Compensation of employees, SA, $M
[~,     TG_H] = get_series_yq('A2302919C');   % Social assistance benefits, SA, $M
[~,     Y_H]  = get_series_yq('A2302939L');   % Gross disposable income, SA, $M (cross-check)
[~,     C_H]  = get_series_yq('A2304037L');   % Final consumption expenditure (nominal), SA, $M

assert(~isempty(W_H), 'Series A2302915V not found in Table 20');
assert(~isempty(TG_H), 'Series A2302919C not found in Table 20');

% Mask to quarters where the household-income series are present (the raw
% reader returned only Table-20 rows; get_series returns the full CSV grid
% with NaN elsewhere).
hi_mask   = ~isnan(W_H) & ~isnan(TG_H) & ~isnan(Y_H) & ~isnan(C_H);
yq_hi     = yq_hi(hi_mask);
W_H       = W_H(hi_mask);
TG_H      = TG_H(hi_mask);
Y_H       = Y_H(hi_mask);
C_H       = C_H(hi_mask);

% --- Construct nominal household labour+transfer income ---------------------
labtrans = W_H + TG_H;                    % $M, SA, quarterly

% --- CPI deflator: implicit deflator p_C = nominal consumption / real consumption
%     We already have nominal C in column C_H, and existing extended_dataset.csv
%     has au_consumption in nominal $. Use that consistency: p_C ≡ 1 here, so
%     wt_H_real = log(labtrans) - log(C_real) is the LABOR-INCOME-TO-CONSUMPTION ratio.
%     Alternative: use ABS 5206 IPDs for an explicit p_C. For first pass we use
%     the cleaner ratio form which is what the FR-BDF eq 35 effectively becomes
%     under wp1044's assumption that p_C is the consumption deflator.

% Real consumption per capita is a cleaner reference than yhat_au directly;
% but since the model uses yhat_au as the per-capita output proxy, we form:
%   wt_real_logged = log(labtrans / p_C)
% and the model will reference Delta(wt_real_logged - yhat_au).
% For p_C we use the ABS 5206 IPD for final consumption.

% Households final consumption expenditure IPD, Seasonally Adjusted: A2303940R
fprintf('Reading consumption IPD via get_series...\n');
[yq_ipd, p_C_raw] = get_series_yq('A2303940R');
assert(~isempty(p_C_raw), 'Series A2303940R (Households HFCE IPD, SA) not found in Table 5.');

% Mask to quarters where the IPD is present.
ipd_mask = ~isnan(p_C_raw);
yq_ipd   = yq_ipd(ipd_mask);
p_C_raw  = p_C_raw(ipd_mask);

[common_yq, ia, ib] = intersect(yq_hi, yq_ipd);
labtrans_aligned = labtrans(ia);
p_C_aligned      = p_C_raw(ib);

% Compute log of real household labour+transfer income (× 100 for index form)
labtrans_real = labtrans_aligned ./ (p_C_aligned / 100);    % rebase IPD to fraction
log_lt_real   = log(labtrans_real);

% --- Construct gap variable -------------------------------------------------
% HP filter the log series to get a smooth trend, then take deviation.
% Use lambda = 1600 (standard quarterly filter).
T = numel(log_lt_real);
lambda = 1600;
% Manual HP filter (no Econometrics Toolbox dependency)
I = speye(T);
D = spdiags([ones(T-2,1) -2*ones(T-2,1) ones(T-2,1)], 0:2, T-2, T);
trend  = (I + lambda * (D' * D)) \ log_lt_real;
log_lt_gap = log_lt_real - trend;        % centred at 0 by construction

% --- Merge into extended_dataset.csv ---------------------------------------
% ABS uses end-of-quarter dating (Mar/Jun/Sep/Dec); extended_dataset.csv uses
% start-of-quarter (Jan/Apr/Jul/Oct). Align by year+quarter rather than exact date.
fprintf('Reading %s...\n', ext_csv);
ext = readtable(ext_csv);

ext_dates_num = datenum(ext.date);
[ext_y, ext_m] = datevec(ext_dates_num);
ext_q = floor((ext_m - 1) / 3) + 1;           % 1..4

abs_y = floor((common_yq - 1) / 4);
abs_q = common_yq - 4 * abs_y;                % 1..4 (yq = year*4 + quarter)

wt_H_real_gap = nan(height(ext), 1);
for i = 1:height(ext)
    idx = find(abs_y == ext_y(i) & abs_q == ext_q(i), 1);
    if ~isempty(idx)
        wt_H_real_gap(i) = log_lt_gap(idx);
    end
end

ext.au_wt_H_real_gap = wt_H_real_gap;
writetable(ext, ext_csv);

fprintf('Appended au_wt_H_real_gap to %s (n=%d non-NaN of %d rows).\n', ...
        ext_csv, sum(~isnan(wt_H_real_gap)), height(ext));

% --- Quick diagnostic plot --------------------------------------------------
try
    fig = figure('Visible', 'off');
    common_dates = datenum(abs_y, 3 * abs_q, 1);   % start-of-quarter proxy for the x-axis
    plot(common_dates, log_lt_gap, 'b-', 'LineWidth', 1.2);
    datetick('x', 'yyyy');
    grid on; xlabel('Date'); ylabel('log(W_H+TG_H)/p_C, HP-gap (\lambda=1600)');
    title('AU Household Labor+Transfer Real Income Gap (Round 1.2 source)');
    out_png = fullfile(dataroot, 'wt_H_real_gap_diag.png');
    print(fig, out_png, '-dpng', '-r120');
    close(fig);
    fprintf('Diagnostic plot: %s\n', out_png);
catch ME
    fprintf('Plot skipped: %s\n', ME.message);
end

fprintf('Done.\n');
