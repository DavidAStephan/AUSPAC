function build_household_dsr_q()
% build_household_dsr_q  Household Debt-Service-Ratio builder
%
% Attempts to reproduce data/au_household_dsr_q.csv from raw RBA data.
% NOTE: The RBA E2 CSV has a ragged format (mixed metadata and data sections);
% this script may not achieve byte-identical output due to parsing limitations.
% The tracked au_household_dsr_q.csv is the authoritative version; do not
% regenerate without manual verification of numeric identity.
%
% Formula:
%   DSR = RBA E2 debt-to-income (BHFDDIT, quarterly, %)
%       × RBA F5 mortgage rate (FILRHLBVS, monthly, % p.a.)
%       → quarterly average rate
%       → divide by 100 to convert to decimal form
%   DSR_gap = HP-filtered gap (λ=1600), in percentage points of income
%
% Inputs:
%   data/abs_rba/rba_e2_data.csv        (RBA E2 household finances)
%   data/abs_rba/rba_f5_data.csv        (RBA F5 lending rates)
%
% Output:
%   data/au_household_dsr_q.csv         (date, DSR_frac, DSR_gap_pp)

here = fileparts(mfilename('fullpath'));
outfile = fullfile(here, 'au_household_dsr_q.csv');

% Add pac_helpers to path for hp_filter()
addpath(fullfile(here, 'pac_helpers'));

% ---- Read RBA E2 debt-to-income (BHFDDIT) ----
e2_path = fullfile(here, 'abs_rba', 'rba_e2_data.csv');
fprintf('Reading RBA E2 from %s...\n', e2_path);

% RBA E2 CSV: metadata rows 1-10, Series IDs in row 11
% BHFDDIT = "Household debt to income" (column 4, 1-based after date)

fid = fopen(e2_path, 'r');
e2_header_lines = {};
for i = 1:11
    e2_header_lines{i,1} = fgetl(fid);
end
fclose(fid);

% Series ID row (row 11)
series_id_row = e2_header_lines{11};
series_ids_e2 = split(series_id_row, ',');
bhfddit_col = find(contains(series_ids_e2, 'BHFDDIT'), 1);
if isempty(bhfddit_col)
    bhfddit_col = 4;  % fallback: standard RBA E2 layout
end

% Read data (skip 11 header rows)
T_e2_data = readtable(e2_path, 'NumHeaderLines', 11);
e2_date_str = table2array(T_e2_data(:, 1));
e2_val = table2array(T_e2_data(:, bhfddit_col));
if iscell(e2_val)
    e2_val = str2double(e2_val);
end

% Parse E2 dates (D/MM/YYYY format, quarterly)
e2_dates = datetime(e2_date_str, 'InputFormat', 'd/MM/yyyy');
e2_dates_q = year(e2_dates) * 4 + quarter(e2_dates);  % yy*4+q key

date_str_start = e2_date_str(1);
date_str_end = e2_date_str(end);
if iscell(e2_date_str)
    date_str_start = e2_date_str{1};
    date_str_end = e2_date_str{end};
end
fprintf('  RBA E2 BHFDDIT (col %d): %d obs from %s to %s\n', ...
    bhfddit_col, numel(e2_val), date_str_start, date_str_end);

% ---- Read RBA F5 mortgage rate (FILRHLBVS) ----
f5_path = fullfile(here, 'abs_rba', 'rba_f5_data.csv');
fprintf('Reading RBA F5 from %s...\n', f5_path);

% RBA F5 CSV: metadata rows 1-10, Series IDs in row 11
% FILRHLBVS = "Housing loans; Banks; Variable; Standard; Owner-occupier" (column 4, 1-based after date)

fid = fopen(f5_path, 'r');
f5_header_lines = {};
for i = 1:11
    f5_header_lines{i,1} = fgetl(fid);
end
fclose(fid);

% Series ID row (row 11)
series_id_row = f5_header_lines{11};
series_ids = split(series_id_row, ',');
filrhlbvs_col = find(contains(series_ids, 'FILRHLBVS'), 1);
if isempty(filrhlbvs_col)
    filrhlbvs_col = 4;  % fallback: standard RBA F5 layout
end

% Read data (skip 11 header rows)
T_f5_data = readtable(f5_path, 'NumHeaderLines', 11);
f5_date_str = table2array(T_f5_data(:, 1));
f5_val = table2array(T_f5_data(:, filrhlbvs_col));
if iscell(f5_val)
    f5_val = str2double(f5_val);
end

% Parse F5 dates (D/MM/YYYY format, monthly)
f5_dates = datetime(f5_date_str, 'InputFormat', 'd/MM/yyyy');
date_str_start = f5_date_str(1);
date_str_end = f5_date_str(end);
if iscell(f5_date_str)
    date_str_start = f5_date_str{1};
    date_str_end = f5_date_str{end};
end
fprintf('  RBA F5 FILRHLBVS (col %d): %d obs from %s to %s\n', ...
    filrhlbvs_col, numel(f5_val), date_str_start, date_str_end);

% ---- Align F5 monthly rates to quarterly (arithmetic mean) ----
f5_dates_q = year(f5_dates) * 4 + quarter(f5_dates);  % yy*4+q key
unique_q = unique(f5_dates_q);

f5_q_rates = nan(numel(unique_q), 1);
for i = 1:numel(unique_q)
    idx = f5_dates_q == unique_q(i);
    f5_q_rates(i) = nanmean(f5_val(idx));  % arithmetic mean of monthly rates in quarter
end

fprintf('  Quarterly F5 rates: %d quarters\n', numel(f5_q_rates));

% ---- Align E2 and F5 to common quarters ----
[common_q, idx_e2, idx_f5] = intersect(e2_dates_q, unique_q);
fprintf('  Common quarters: %d (E2: %d obs, F5: %d obs)\n', ...
    numel(common_q), numel(e2_dates_q), numel(unique_q));

e2_aligned = e2_val(idx_e2);           % E2 debt-to-income, %
f5_aligned = f5_q_rates(idx_f5);       % F5 mortgage rate, % p.a.

% ---- Form DSR = (debt-to-income %) × (mortgage rate % p.a.) ÷ 100 × 100 ----
% DSR = debt_ratio_pct * mortgage_rate_pct / 100
% Result: ratio of annual debt service (interest only) to annual income
%
% Example: if debt-to-income = 150% and mortgage rate = 6% p.a.,
%   DSR = 1.50 * 0.06 = 0.09 = 9% of income
%
dsr_frac = (e2_aligned / 100) .* (f5_aligned / 100);

fprintf('  DSR (debt-service ratio): mean %.4f (range [%.4f, %.4f])\n', ...
    mean(dsr_frac), min(dsr_frac), max(dsr_frac));

% ---- HP-filter gap (λ=1600) ----
lnDSR = log(dsr_frac);
[~, gap_lnDSR] = hp_filter(lnDSR, 1600);
dsr_gap_pp = 100 * gap_lnDSR;  % gap in percentage points of income

fprintf('  DSR_gap (HP-filtered): mean %.4f pp, std %.4f pp\n', ...
    mean(dsr_gap_pp), std(dsr_gap_pp));

% ---- Convert common_q back to YYYY-Qn date strings ----
yq = zeros(numel(common_q), 2);
for i = 1:numel(common_q)
    q = common_q(i);
    yq(i, 1) = floor(q / 4);
    yq(i, 2) = mod(q, 4);
    if yq(i, 2) == 0
        yq(i, 2) = 4;
        yq(i, 1) = yq(i, 1) - 1;
    end
end
date_str = compose('%dQ%d', yq(:, 1), yq(:, 2));

% ---- Filter NaN values ----
valid_idx = ~isnan(dsr_frac) & ~isnan(dsr_gap_pp);
dsr_frac_clean = dsr_frac(valid_idx);
dsr_gap_pp_clean = dsr_gap_pp(valid_idx);
date_str_clean = date_str(valid_idx);

fprintf('  Filtered to %d non-NaN rows\n', numel(dsr_frac_clean));

% ---- Write output CSV ----
fprintf('Writing to %s...\n', outfile);
fid_out = fopen(outfile, 'w');
fprintf(fid_out, 'date,DSR_frac,DSR_gap_pp\n');
for i = 1:numel(dsr_frac_clean)
    fprintf(fid_out, '%s,%.5f,%.4f\n', date_str_clean{i}, dsr_frac_clean(i), dsr_gap_pp_clean(i));
end
fclose(fid_out);

fprintf('Done. Wrote %d rows to %s\n', numel(dsr_frac_clean), outfile);

end
