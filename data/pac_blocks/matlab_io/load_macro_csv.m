function [yq, vals] = load_macro_csv(file, colname)
%LOAD_MACRO_CSV  Read one named column + a quarter key from a tidy CSV
%   (dataset.csv, extended_dataset.csv, house_price_spliced.csv, dwelling_data_*.csv,
%   mining_investment_quarterly_cvm.csv, market_sector_*.csv, ...).
%   [yq, vals] = load_macro_csv(file, colname)
%   The value column is selected BY NAME (exact, then case-insensitive). The date
%   column is auto-detected from common names (date/time/TIME_PERIOD/quarter/...);
%   if none match, column 1 is used. Dates may be datetime, 'YYYY-Qn', or date
%   strings (handled by to_yq). NaN values and unparseable dates are dropped.
opts = detectImportOptions(file, 'VariableNamingRule', 'preserve');
T = readtable(file, opts);
vn = T.Properties.VariableNames;

vi = find(strcmp(vn, colname), 1);
if isempty(vi), vi = find(strcmpi(vn, colname), 1); end
assert(~isempty(vi), 'load_macro_csv: column "%s" not found in %s', colname, file);
vals = T{:, vi};
if iscell(vals), vals = str2double(vals); end
vals = double(vals);

datecands = {'date','time','TIME_PERIOD','quarter','period','obs','observation_date'};
di = [];
for c = 1:numel(datecands)
    di = find(strcmpi(vn, datecands{c}), 1);
    if ~isempty(di), break; end
end
if isempty(di), di = 1; end
yq = to_yq(T{:, di});

keep = ~isnan(yq) & ~isnan(vals);
yq = yq(keep); vals = vals(keep);
end
