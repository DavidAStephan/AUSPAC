function [yq, vals, seriesType] = load_abs_csv_col(file, colIndex, requireSA)
%LOAD_ABS_CSV_COL  Read ONE column from a raw ABS time-series CSV, with the
%   Series-Type (Seasonally Adjusted) guard that prevents the documented
%   Trend-vs-SA column bug.
%
%   [yq, vals] = load_abs_csv_col(file, colIndex)            % asserts SA
%   [yq, vals] = load_abs_csv_col(file, colIndex, false)     % no SA assert
%   [yq, vals, seriesType] = load_abs_csv_col(...)
%
%   colIndex is 1-BASED MATLAB (= Python 0-based index + 1). Rows are returned
%   from the first data row (first row whose column 1 is a DD/MM/YYYY date)
%   to the end, with vals carrying NaN where a cell is blank/non-numeric, so two
%   columns read from the same file stay ROW-ALIGNED and the caller masks jointly
%   (mirrors the Python col()/mask pattern in estimate_inventories_ecm.py).
if nargin < 3, requireSA = true; end
C = readcell(file);
nrow = size(C, 1);

% locate the Series-Type row (column 1 == 'Series Type'; fallback to row 3)
st = 3;
for i = 1:min(15, nrow)
    if (ischar(C{i,1}) || isstring(C{i,1})) && strcmpi(strtrim(string(C{i,1})), 'Series Type')
        st = i; break;
    end
end
seriesType = cell2str_safe(C{st, colIndex});
if requireSA
    assert(contains(seriesType, 'Seasonally Adjusted'), ...
        'load_abs_csv_col: col %d Series-Type = "%s" is not Seasonally Adjusted (%s)', ...
        colIndex, seriesType, file);
end

% first data row: column 1 is a date (datetime, or 'DD/MM/YYYY' with two slashes)
d0 = 0;
for i = 1:nrow
    x = C{i,1};
    if isdatetime(x) || ((ischar(x) || isstring(x)) && count(string(x), '/') == 2)
        d0 = i; break;
    end
end
assert(d0 > 0, 'load_abs_csv_col: no data rows found in %s', file);

rows = d0:nrow;
yq = nan(numel(rows), 1); vals = nan(numel(rows), 1);
for j = 1:numel(rows)
    x = C{rows(j), 1};
    if isdatetime(x), dt = x;
    elseif ischar(x) || isstring(x), dt = datetime(string(x), 'InputFormat', 'dd/MM/yyyy');
    else, dt = NaT; end
    if ~isnat(dt), yq(j) = year(dt)*4 + quarter(dt); end
    y = C{rows(j), colIndex};
    if isnumeric(y) && isscalar(y) && ~isnan(y), vals(j) = y;
    elseif ischar(y) || isstring(y), vals(j) = str2double(y); end
end
keep = ~isnan(yq);          % drop trailing/blank rows with no parseable date
yq = yq(keep); vals = vals(keep);
end
